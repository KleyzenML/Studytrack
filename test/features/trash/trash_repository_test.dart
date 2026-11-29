import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/features/trash/data/trash_repository_impl.dart';
import 'package:studytrack/features/trash/domain/trash_item.dart';

void main() {
  late AppDatabase db;
  late TrashRepositoryImpl repo;
  final base = DateTime.utc(2026, 11, 10, 12).millisecondsSinceEpoch;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TrashRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> note(String id, {int? deleted, String title = '', String content = ''}) {
    return db.into(db.notes).insert(
          NotesCompanion.insert(
            id: id,
            title: Value(title),
            content: Value(content),
            createdAt: base,
            updatedAt: base,
            deletedAt: Value(deleted),
          ),
        );
  }

  Future<void> task(String id, {int? deleted, String? parent}) {
    return db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            title: 'Задача $id',
            parentId: Value(parent),
            createdAt: base,
            updatedAt: base,
            deletedAt: Value(deleted),
          ),
        );
  }

  Future<void> entry(String id, String mode, String date, {int? deleted}) {
    return db.into(db.journalEntries).insert(
          JournalEntriesCompanion.insert(
            id: id,
            mode: mode,
            entryDate: date,
            entryAt: base,
            createdAt: base,
            updatedAt: base,
            deletedAt: Value(deleted),
          ),
        );
  }

  Future<void> goal(String id, {int? deleted}) {
    return db.into(db.goals).insert(
          GoalsCompanion.insert(
            id: id,
            title: 'Цель $id',
            horizon: 'short',
            createdAt: base,
            updatedAt: base,
            deletedAt: Value(deleted),
          ),
        );
  }

  Future<void> achievement(String id, {int? deleted}) {
    return db.into(db.achievements).insert(
          AchievementsCompanion.insert(
            id: id,
            title: 'Достижение $id',
            achievedOn: '2026-11-01',
            createdAt: base,
            updatedAt: base,
            deletedAt: Value(deleted),
          ),
        );
  }

  Future<List<TrashItem>> items() => repo.watchItems().first;

  test('в корзине только удалённое, из всех пяти разделов, свежее первым',
      () async {
    await note('n-live');
    await note('n-del', deleted: base + 1, content: '\nТекст заметки');
    await task('t-del', deleted: base + 2);
    await entry('j-del', 'free', '2026-11-09', deleted: base + 3);
    await goal('g-del', deleted: base + 4);
    await achievement('a-del', deleted: base + 5);
    await goal('g-live');

    final list = await items();
    expect(
      [for (final i in list) i.key],
      [
        'achievement:a-del',
        'goal:g-del',
        'journal:j-del',
        'task:t-del',
        'note:n-del',
      ],
    );
    expect(list.last.title, 'Текст заметки');
    expect(list.first.deletedAt, DateTime.utc(2026, 11, 10, 12).add(const Duration(milliseconds: 5)));
  });

  test('поток обновляется, когда запись удаляют или возвращают', () async {
    await note('n1', deleted: base);
    final stream = repo.watchItems();
    final emitted = <int>[];
    final sub = stream.listen((l) => emitted.add(l.length));

    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(emitted.last, 1);

    await repo.restore(TrashKind.note, 'n1');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(emitted.last, 0);

    await sub.cancel();
  });

  group('restore', () {
    test('заметка, задача, цель, достижение возвращаются', () async {
      await note('n', deleted: base);
      await task('t', deleted: base);
      await goal('g', deleted: base);
      await achievement('a', deleted: base);

      for (final k in [
        (TrashKind.note, 'n'),
        (TrashKind.task, 't'),
        (TrashKind.goal, 'g'),
        (TrashKind.achievement, 'a'),
      ]) {
        expect(await repo.restore(k.$1, k.$2), RestoreResult.restored);
      }
      expect(await items(), isEmpty);
    });

    test('несуществующая или не удалённая запись — notFound', () async {
      await note('live');
      expect(await repo.restore(TrashKind.note, 'nope'), RestoreResult.notFound);
      expect(await repo.restore(TrashKind.note, 'live'), RestoreResult.notFound);
    });

    test('подзадачу нельзя вернуть, пока удалён родитель', () async {
      await task('p', deleted: base);
      await task('c', deleted: base, parent: 'p');

      expect(
        await repo.restore(TrashKind.task, 'c'),
        RestoreResult.parentDeleted,
      );
      expect(await repo.restore(TrashKind.task, 'p'), RestoreResult.restored);
      expect(await repo.restore(TrashKind.task, 'c'), RestoreResult.restored);
    });

    test('структурированная запись не возвращается, если день занят',
        () async {
      await entry('old', 'structured', '2026-11-09', deleted: base);
      await entry('new', 'structured', '2026-11-09');

      expect(
        await repo.restore(TrashKind.journal, 'old'),
        RestoreResult.structuredDayTaken,
      );
      expect((await items()).length, 1);
    });

    test('свободная запись и структурированная в свободный день возвращаются',
        () async {
      await entry('free', 'free', '2026-11-09', deleted: base);
      await entry('free2', 'free', '2026-11-09');
      await entry('s', 'structured', '2026-11-08', deleted: base);

      expect(await repo.restore(TrashKind.journal, 'free'), RestoreResult.restored);
      expect(await repo.restore(TrashKind.journal, 's'), RestoreResult.restored);
    });
  });

  group('deleteForever', () {
    test('стирает только записи из корзины', () async {
      await note('live');
      await note('del', deleted: base);

      await repo.deleteForever(TrashKind.note, 'live');
      await repo.deleteForever(TrashKind.note, 'del');

      expect((await db.select(db.notes).get()).map((n) => n.id), ['live']);
    });

    test('у заметки не остаётся ничьих тегов-сирот', () async {
      await note('del', deleted: base);
      await db.into(db.tags).insert(TagsCompanion.insert(id: 'tag', name: 'идея'));
      await db
          .into(db.noteTags)
          .insert(NoteTagsCompanion.insert(noteId: 'del', tagId: 'tag'));

      await repo.deleteForever(TrashKind.note, 'del');

      expect(await db.select(db.tags).get(), isEmpty);
    });

    test('цель стирается вместе с этапами, достижение остаётся без цели',
        () async {
      await goal('g', deleted: base);
      await db.into(db.goalMilestones).insert(
            GoalMilestonesCompanion.insert(id: 'm', goalId: 'g', title: 'Этап'),
          );
      await db.into(db.achievements).insert(
            AchievementsCompanion.insert(
              id: 'a',
              title: 'Итог',
              achievedOn: '2026-11-01',
              goalId: const Value('g'),
              createdAt: base,
              updatedAt: base,
            ),
          );

      await repo.deleteForever(TrashKind.goal, 'g');

      expect(await db.select(db.goalMilestones).get(), isEmpty);
      final a = await db.select(db.achievements).getSingle();
      expect(a.goalId, isNull);
    });

    test('ответы дневника стираются вместе с записью', () async {
      await entry('j', 'structured', '2026-11-09', deleted: base);
      await db.into(db.journalAnswers).insert(
            JournalAnswersCompanion.insert(
              id: 'ans',
              entryId: 'j',
              questionKey: 'feel',
              scaleValue: const Value(4),
            ),
          );

      await repo.deleteForever(TrashKind.journal, 'j');

      expect(await db.select(db.journalAnswers).get(), isEmpty);
    });
  });

  test('emptyTrash стирает всё удалённое и не трогает живое', () async {
    await note('n-live');
    await note('n', deleted: base);
    await task('t', deleted: base);
    await entry('j', 'free', '2026-11-09', deleted: base);
    await goal('g', deleted: base);
    await achievement('a', deleted: base);

    expect(await repo.emptyTrash(), 5);
    expect(await items(), isEmpty);
    expect((await db.select(db.notes).get()).single.id, 'n-live');
    expect(await repo.emptyTrash(), 0);
  });
}
