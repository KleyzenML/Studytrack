import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart' hide Tracker;
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/data/analytics_repository_impl.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';

void main() {
  late AppDatabase db;
  late AnalyticsRepositoryImpl repo;
  final now = DateTime(2026, 11, 25, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = AnalyticsRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<Tracker>> trackers() => repo.watchTrackers().first;
  Future<Tracker> byKey(String key) async =>
      (await trackers()).firstWhere((t) => t.key == key);

  LocalDate d(String iso) => LocalDate.parse(iso);

  group('показатели', () {
    test('встроенные созданы выключенными', () async {
      final list = await trackers();
      expect(list.length, 7);
      expect(list.every((t) => t.isBuiltin && !t.isActive), isTrue);
      expect([for (final t in list) t.key], [
        'sleep',
        'mood',
        'energy',
        'water',
        'activity',
        'social_media',
        'study',
      ]);
    });

    test('ensureBuiltinTrackers возвращает удалённый и не дублирует', () async {
      await (db.delete(db.trackers)..where((t) => t.key.equals('water'))).go();
      expect((await trackers()).length, 6);

      await repo.ensureBuiltinTrackers();
      await repo.ensureBuiltinTrackers();

      final list = await trackers();
      expect(list.length, 7);
      expect(list.where((t) => t.key == 'water').length, 1);
    });

    test('setActive включает и выключает, история остаётся', () async {
      final mood = await byKey('mood');
      await repo.setActive(mood.id, active: true);
      await repo.setEntry(mood.id, d('2026-11-25'), 4);
      await repo.setActive(mood.id, active: false);

      expect((await byKey('mood')).isActive, isFalse);
      expect((await repo.watchEntries(mood.id).first).length, 1);
    });

    test('свой показатель: создаётся активным, идёт после встроенных',
        () async {
      final id = await repo.createTracker(
        const TrackerDraft(
          name: '  Чтение  ',
          type: TrackerType.number,
          unit: 'стр.',
          minValue: 0,
        ),
      );
      final list = await trackers();
      final custom = list.last;
      expect(custom.id, id);
      expect(custom.name, 'Чтение');
      expect(custom.unit, 'стр.');
      expect(custom.isBuiltin, isFalse);
      expect(custom.isActive, isTrue);
      expect(custom.key, isNull);
      expect(custom.sortOrder, greaterThan(list[list.length - 2].sortOrder));
    });

    test('длительность всегда в минутах, у «да/нет» границ нет', () async {
      await repo.createTracker(
        const TrackerDraft(name: 'Прогулка', type: TrackerType.duration, unit: 'км'),
      );
      await repo.createTracker(
        const TrackerDraft(
          name: 'Зарядка',
          type: TrackerType.boolean,
          unit: 'раз',
          minValue: 3,
          maxValue: 9,
        ),
      );
      final list = await trackers();
      final walk = list.firstWhere((t) => t.name == 'Прогулка');
      final gym = list.firstWhere((t) => t.name == 'Зарядка');
      expect(walk.unit, 'min');
      expect(gym.unit, isNull);
      expect(gym.minValue, isNull);
      expect(gym.maxValue, isNull);
    });

    test('неверные данные не сохраняются', () async {
      expect(
        () => repo.createTracker(
          const TrackerDraft(name: ' ', type: TrackerType.number),
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.createTracker(
          const TrackerDraft(
            name: 'x',
            type: TrackerType.scale,
            minValue: 1,
            maxValue: 20,
          ),
        ),
        throwsArgumentError,
      );
      expect((await trackers()).length, 7);
    });

    test('updateTracker меняет название и границы, но не тип', () async {
      final id = await repo.createTracker(
        const TrackerDraft(name: 'A', type: TrackerType.number),
      );
      await repo.updateTracker(
        id,
        const TrackerDraft(
          name: 'B',
          type: TrackerType.boolean, // будет проигнорирован
          unit: 'шт',
          minValue: 1,
          maxValue: 9,
        ),
      );
      final t = (await trackers()).firstWhere((t) => t.id == id);
      expect(t.name, 'B');
      expect(t.type, TrackerType.number);
      expect(t.unit, 'шт');
      expect(t.maxValue, 9);
    });

    test('встроенный нельзя ни изменить, ни удалить', () async {
      final sleep = await byKey('sleep');
      await expectLater(
        () => repo.updateTracker(
          sleep.id,
          const TrackerDraft(name: 'X', type: TrackerType.number),
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => repo.deleteTracker(sleep.id), throwsArgumentError);
    });

    test('удаление своего показателя стирает и его историю', () async {
      final id = await repo.createTracker(
        const TrackerDraft(name: 'A', type: TrackerType.number),
      );
      await repo.setEntry(id, d('2026-11-24'), 3);
      await repo.setEntry(id, d('2026-11-25'), 5);

      await repo.deleteTracker(id);

      expect((await trackers()).any((t) => t.id == id), isFalse);
      expect(await db.select(db.analyticsEntries).get(), isEmpty);
    });
  });

  group('значения', () {
    test('одно значение в день: повтор заменяет прежнее', () async {
      final sleep = await byKey('sleep');
      await repo.setEntry(sleep.id, d('2026-11-25'), 6);
      await repo.setEntry(sleep.id, d('2026-11-25'), 7.5);

      final list = await repo.watchEntries(sleep.id).first;
      expect(list.length, 1);
      expect(list.single.value, 7.5);
    });

    test('значения вне границ и для чужого показателя отклоняются', () async {
      final sleep = await byKey('sleep');
      final mood = await byKey('mood');
      await expectLater(
        () => repo.setEntry(sleep.id, d('2026-11-25'), 30), throwsArgumentError);
      await expectLater(
        () => repo.setEntry(sleep.id, d('2026-11-25'), -1), throwsArgumentError);
      await expectLater(
        () => repo.setEntry(mood.id, d('2026-11-25'), 3.5), throwsArgumentError);
      await expectLater(
        () => repo.setEntry(mood.id, d('2026-11-25'), 6), throwsArgumentError);
      await expectLater(
        () => repo.setEntry('нет такого', d('2026-11-25'), 1), throwsArgumentError);
      expect(await db.select(db.analyticsEntries).get(), isEmpty);
    });

    test('watchEntries: свежие первыми; watchEntriesIn: только период', () async {
      final sleep = await byKey('sleep');
      for (final day in ['2026-11-22', '2026-11-24', '2026-11-26', '2026-11-30']) {
        await repo.setEntry(sleep.id, d(day), 7);
      }
      final all = await repo.watchEntries(sleep.id).first;
      expect([for (final e in all) e.date.toIso()], [
        '2026-11-30',
        '2026-11-26',
        '2026-11-24',
        '2026-11-22',
      ]);

      final inRange = await repo
          .watchEntriesIn(DateRange(d('2026-11-23'), d('2026-11-29')))
          .first;
      expect([for (final e in inRange) e.date.toIso()], [
        '2026-11-24',
        '2026-11-26',
      ]);
    });

    test('deleteEntry стирает только выбранный день', () async {
      final sleep = await byKey('sleep');
      await repo.setEntry(sleep.id, d('2026-11-24'), 7);
      await repo.setEntry(sleep.id, d('2026-11-25'), 8);

      await repo.deleteEntry(sleep.id, d('2026-11-24'));

      final list = await repo.watchEntries(sleep.id).first;
      expect(list.single.date, d('2026-11-25'));
    });
  });

  Future<void> insertJournal(
    String id,
    String mode,
    String date, {
    bool deleted = false,
    Map<String, ({int? scale, String? text})> answers = const {},
  }) async {
    final ms = now.toUtc().millisecondsSinceEpoch;
    await db.into(db.journalEntries).insert(
          JournalEntriesCompanion.insert(
            id: id,
            mode: mode,
            entryDate: date,
            entryAt: ms,
            createdAt: ms,
            updatedAt: ms,
            deletedAt: Value(deleted ? ms : null),
          ),
        );
    var n = 0;
    for (final e in answers.entries) {
      await db.into(db.journalAnswers).insert(
            JournalAnswersCompanion.insert(
              id: '$id-${n++}',
              entryId: id,
              questionKey: e.key,
              scaleValue: Value(e.value.scale),
              answerText: Value(e.value.text),
            ),
          );
    }
  }

  group('подсказки из дневника', () {
    test('настроение и энергия берутся из структурированной записи дня',
        () async {
      await insertJournal(
        'j1',
        'structured',
        '2026-11-25',
        answers: {
          'feel': (scale: 4, text: 'хорошо'),
          'energy': (scale: 2, text: null),
          'proud_of': (scale: null, text: 'сделал'),
        },
      );
      final s = await repo.watchJournalSuggestions(d('2026-11-25')).first;
      expect(s, {'mood': 4.0, 'energy': 2.0});
    });

    test('нет записи, удалённая или свободная — подсказок нет', () async {
      await insertJournal('free', 'free', '2026-11-25');
      await insertJournal(
        'gone',
        'structured',
        '2026-11-24',
        deleted: true,
        answers: {'feel': (scale: 5, text: null)},
      );
      expect(await repo.watchJournalSuggestions(d('2026-11-25')).first, isEmpty);
      expect(await repo.watchJournalSuggestions(d('2026-11-24')).first, isEmpty);
      expect(await repo.watchJournalSuggestions(d('2026-11-20')).first, isEmpty);
    });

    test('вопрос без оценки подсказки не даёт', () async {
      await insertJournal(
        'j',
        'structured',
        '2026-11-25',
        answers: {'feel': (scale: null, text: 'так себе')},
      );
      expect(await repo.watchJournalSuggestions(d('2026-11-25')).first, isEmpty);
    });
  });

  group('недельный обзор', () {
    final week = DateRange(d('2026-11-23'), d('2026-11-29'));

    int ms(DateTime local) => local.toUtc().millisecondsSinceEpoch;

    Future<void> task(
      String id,
      String title, {
      String status = 'done',
      DateTime? completed,
      String? parent,
      bool deleted = false,
    }) {
      final created = ms(now);
      return db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: id,
              title: title,
              status: Value(status),
              parentId: Value(parent),
              completedAt: Value(completed == null ? null : ms(completed)),
              createdAt: created,
              updatedAt: created,
              deletedAt: Value(deleted ? created : null),
            ),
          );
    }

    test('пустая неделя', () async {
      final review = await repo.watchWeeklyReview(week).first;
      expect(review.isEmpty, isTrue);
      expect(review.range, week);
    });

    test('показатели: итоги только по активным', () async {
      final sleep = await byKey('sleep');
      final mood = await byKey('mood');
      await repo.setActive(sleep.id, active: true);
      await repo.setEntry(sleep.id, d('2026-11-24'), 6);
      await repo.setEntry(sleep.id, d('2026-11-25'), 8);
      await repo.setEntry(sleep.id, d('2026-11-30'), 1); // другая неделя
      await repo.setEntry(mood.id, d('2026-11-24'), 5); // выключен

      final review = await repo.watchWeeklyReview(week).first;
      expect(review.summaries.length, 1);
      expect(review.summaries.single.tracker.id, sleep.id);
      expect(review.summaries.single.stats.average, 7);
      expect(review.hasTrackerData, isTrue);
      expect(review.isEmpty, isFalse);
    });

    test('задачи: только выполненные за неделю, без подзадач и удалённых',
        () async {
      await task('t1', 'Отчёт', completed: DateTime(2026, 11, 25, 12));
      await task('t0', 'Раньше', completed: DateTime(2026, 11, 22, 23, 59));
      await task('t2', 'Позже', completed: DateTime(2026, 11, 30, 0, 1));
      await task('t3', 'Не сделана', status: 'todo');
      await task('t4', 'Подзадача', completed: DateTime(2026, 11, 25), parent: 't1');
      await task('t5', 'Удалена', completed: DateTime(2026, 11, 25), deleted: true);
      // Границы недели включены: полночь понедельника и конец воскресенья.
      await task('t6', 'В понедельник', completed: DateTime(2026, 11, 23));
      await task('t7', 'В воскресенье', completed: DateTime(2026, 11, 29, 23, 59));

      final review = await repo.watchWeeklyReview(week).first;
      expect(review.completedTasks, ['В понедельник', 'Отчёт', 'В воскресенье']);
    });

    test('этапы целей: выполненные за неделю, цель не удалена', () async {
      final created = ms(now);
      for (final g in [('g1', 'Выучить язык', false), ('g2', 'Удалённая', true)]) {
        await db.into(db.goals).insert(
              GoalsCompanion.insert(
                id: g.$1,
                title: g.$2,
                horizon: 'short',
                createdAt: created,
                updatedAt: created,
                deletedAt: Value(g.$3 ? created : null),
              ),
            );
      }
      Future<void> milestone(String id, String goal, String title, bool done, DateTime? at) {
        return db.into(db.goalMilestones).insert(
              GoalMilestonesCompanion.insert(
                id: id,
                goalId: goal,
                title: title,
                isDone: Value(done),
                doneAt: Value(at == null ? null : ms(at)),
              ),
            );
      }

      await milestone('m1', 'g1', 'Алфавит', true, DateTime(2026, 11, 26, 9));
      await milestone('m2', 'g1', 'Слова', true, DateTime(2026, 11, 10, 9));
      await milestone('m3', 'g1', 'Грамматика', false, null);
      await milestone('m4', 'g2', 'Чужой', true, DateTime(2026, 11, 26, 9));

      final review = await repo.watchWeeklyReview(week).first;
      expect(review.milestones.length, 1);
      expect(review.milestones.single.title, 'Алфавит');
      expect(review.milestones.single.goalTitle, 'Выучить язык');
    });

    test('достижения за неделю, без удалённых', () async {
      final created = ms(now);
      Future<void> ach(String id, String title, String on, {bool deleted = false}) {
        return db.into(db.achievements).insert(
              AchievementsCompanion.insert(
                id: id,
                title: title,
                achievedOn: on,
                createdAt: created,
                updatedAt: created,
                deletedAt: Value(deleted ? created : null),
              ),
            );
      }

      await ach('a1', 'Сдал экзамен', '2026-11-27');
      await ach('a2', 'Давнее', '2026-10-01');
      await ach('a3', 'Удалено', '2026-11-27', deleted: true);

      final review = await repo.watchWeeklyReview(week).first;
      expect(review.achievements, ['Сдал экзамен']);
    });

    test('дневник: «чем горжусь» и «что улучшить» из записей недели', () async {
      await insertJournal(
        'j1',
        'structured',
        '2026-11-24',
        answers: {
          'proud_of': (scale: null, text: ' Закончил главу '),
          'improve': (scale: null, text: 'Раньше ложиться'),
          'went_well': (scale: null, text: 'не должно попасть'),
        },
      );
      await insertJournal(
        'j2',
        'structured',
        '2026-11-26',
        answers: {
          'proud_of': (scale: null, text: '   '),
          'improve': (scale: null, text: 'Меньше телефона'),
        },
      );
      await insertJournal(
        'old',
        'structured',
        '2026-11-10',
        answers: {'proud_of': (scale: null, text: 'давно')},
      );
      await insertJournal(
        'del',
        'structured',
        '2026-11-25',
        deleted: true,
        answers: {'proud_of': (scale: null, text: 'удалено')},
      );

      final review = await repo.watchWeeklyReview(week).first;
      expect(review.proudOf, ['Закончил главу']);
      expect(review.improve, ['Раньше ложиться', 'Меньше телефона']);
    });

    test('поток обновляется при новых записях', () async {
      final sleep = await byKey('sleep');
      await repo.setActive(sleep.id, active: true);

      final counts = <int>[];
      final sub = repo.watchWeeklyReview(week).listen(
            (r) => counts.add(r.summaries.single.stats.count),
          );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.setEntry(sleep.id, d('2026-11-24'), 7);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(counts.first, 0);
      expect(counts.last, 1);
      await sub.cancel();
    });
  });
}
