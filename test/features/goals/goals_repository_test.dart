import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/data/achievements_repository_impl.dart';
import 'package:studytrack/features/goals/data/goals_repository_impl.dart';
import 'package:studytrack/features/goals/domain/achievement.dart'
    as domain_a;
import 'package:studytrack/features/goals/domain/goal.dart' as domain;

void main() {
  late AppDatabase db;
  late GoalsRepositoryImpl goals;
  late AchievementsRepositoryImpl achievements;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 18, 10);
    goals = GoalsRepositoryImpl(db, clock: () => now);
    achievements = AchievementsRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<domain.Goal>> all() => goals.watchGoals().first;

  Future<void> insertTask(String id, {String status = 'todo', String title = 'Задача'}) async {
    final ms = now.toUtc().millisecondsSinceEpoch;
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            title: title,
            status: Value(status),
            createdAt: ms,
            updatedAt: ms,
          ),
        );
  }

  group('цели', () {
    test('сохраняет цель, этапы по порядку и читает обратно', () async {
      final id = await goals.save(
        domain.GoalDraft(
          title: ' Выучить английский ',
          description: 'до B2',
          horizon: domain.GoalHorizon.long,
          deadline: LocalDate(2027, 6, 1),
          milestones: const [
            domain.MilestoneDraft(title: 'A2'),
            domain.MilestoneDraft(title: 'B1'),
            domain.MilestoneDraft(title: '  '), // пустой — не сохраняется
          ],
        ),
      );
      final goal = (await goals.getGoal(id))!;
      expect(goal.title, 'Выучить английский');
      expect(goal.horizon, domain.GoalHorizon.long);
      expect(goal.deadline, LocalDate(2027, 6, 1));
      expect(goal.status, domain.GoalStatus.active);
      expect(goal.milestones.map((m) => m.title), ['A2', 'B1']);
      expect(goal.milestones.every((m) => !m.isDone && m.doneAt == null), isTrue);
    });

    test('пустое название не принимается', () async {
      expect(() => goals.save(const domain.GoalDraft(title: ' ')), throwsArgumentError);
    });

    test('отметка этапа запоминает время, повторное сохранение его не меняет', () async {
      final id = await goals.save(
        const domain.GoalDraft(
          title: 'Цель',
          milestones: [domain.MilestoneDraft(title: 'Этап')],
        ),
      );
      var goal = (await goals.getGoal(id))!;
      final milestoneId = goal.milestones.single.id;

      await goals.save(
        domain.GoalDraft(
          id: id,
          title: 'Цель',
          milestones: [domain.MilestoneDraft(id: milestoneId, title: 'Этап', isDone: true)],
        ),
      );
      goal = (await goals.getGoal(id))!;
      final firstDoneAt = goal.milestones.single.doneAt;
      expect(goal.milestones.single.isDone, isTrue);
      expect(firstDoneAt, isNotNull);

      now = now.add(const Duration(days: 2));
      await goals.save(
        domain.GoalDraft(
          id: id,
          title: 'Цель (правка)',
          milestones: [domain.MilestoneDraft(id: milestoneId, title: 'Этап', isDone: true)],
        ),
      );
      goal = (await goals.getGoal(id))!;
      expect(goal.milestones.single.id, milestoneId);
      expect(goal.milestones.single.doneAt, firstDoneAt);

      // Снятие отметки очищает время.
      await goals.save(
        domain.GoalDraft(
          id: id,
          title: 'Цель',
          milestones: [domain.MilestoneDraft(id: milestoneId, title: 'Этап')],
        ),
      );
      goal = (await goals.getGoal(id))!;
      expect(goal.milestones.single.doneAt, isNull);
    });

    test('удалённые из черновика этапы удаляются из базы', () async {
      final id = await goals.save(
        const domain.GoalDraft(
          title: 'Цель',
          milestones: [
            domain.MilestoneDraft(title: 'A'),
            domain.MilestoneDraft(title: 'B'),
          ],
        ),
      );
      final goal = (await goals.getGoal(id))!;
      await goals.save(
        domain.GoalDraft(
          id: id,
          title: 'Цель',
          milestones: [domain.MilestoneDraft(id: goal.milestones[1].id, title: 'B')],
        ),
      );
      expect((await goals.getGoal(id))!.milestones.map((m) => m.title), ['B']);
      expect((await db.select(db.goalMilestones).get()).length, 1);
    });

    test('список содержит этапы, ручной прогресс сохраняется', () async {
      await goals.save(
        const domain.GoalDraft(
          title: 'Без этапов',
          manualProgress: 40,
        ),
      );
      await goals.save(
        const domain.GoalDraft(
          title: 'С этапами',
          milestones: [domain.MilestoneDraft(title: 'x', isDone: true)],
        ),
      );
      final list = await all();
      expect(list.length, 2);
      expect(list.firstWhere((g) => g.title == 'Без этапов').manualProgress, 40);
      expect(list.firstWhere((g) => g.title == 'С этапами').milestones.length, 1);
    });

    test('привязка задач: показываются живые, удалённые скрыты, сами задачи целы', () async {
      await insertTask('t1', title: 'Первая');
      await insertTask('t2', status: 'done', title: 'Вторая');
      final id = await goals.save(
        const domain.GoalDraft(title: 'Цель', linkedTaskIds: ['t1', 't2', 't1']),
      );

      var goal = (await goals.getGoal(id))!;
      expect(goal.linkedTasks.map((t) => t.id).toSet(), {'t1', 't2'});
      expect(goal.linkedTasks.firstWhere((t) => t.id == 't2').isDone, isTrue);

      // Скрытие удалённой задачи.
      await (db.update(db.tasks)..where((t) => t.id.equals('t1')))
          .write(const TasksCompanion(deletedAt: Value(1)));
      goal = (await goals.getGoal(id))!;
      expect(goal.linkedTasks.map((t) => t.id), ['t2']);

      // Отвязка не удаляет задачу.
      await goals.save(domain.GoalDraft(id: id, title: 'Цель'));
      expect((await goals.getGoal(id))!.linkedTasks, isEmpty);
      expect((await db.select(db.tasks).get()).length, 2);
    });

    test('задачи для привязки: открытые, не подзадачи, не удалённые', () async {
      await insertTask('open', title: 'Открытая');
      await insertTask('done', status: 'done');
      await insertTask('gone');
      await (db.update(db.tasks)..where((t) => t.id.equals('gone')))
          .write(const TasksCompanion(deletedAt: Value(1)));
      final ms = now.toUtc().millisecondsSinceEpoch;
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'sub',
              title: 'Подзадача',
              parentId: const Value('open'),
              createdAt: ms,
              updatedAt: ms,
            ),
          );
      final linkable = await goals.watchLinkableTasks().first;
      expect(linkable.map((t) => t.id), ['open']);
    });

    test('удаление скрывает цель, возврат показывает, очистка стирает вместе с этапами', () async {
      final id = await goals.save(
        const domain.GoalDraft(
          title: 'Цель',
          milestones: [domain.MilestoneDraft(title: 'x')],
        ),
      );
      await goals.softDelete(id);
      expect(await all(), isEmpty);
      expect(await goals.getGoal(id), isNull);
      await goals.restore(id);
      expect((await all()).length, 1);

      await goals.softDelete(id);
      now = now.add(const Duration(days: 31));
      expect(await goals.purgeDeleted(olderThan: const Duration(days: 30)), 1);
      expect(await db.select(db.goalMilestones).get(), isEmpty);
    });
  });

  group('достижения', () {
    domain_a.AchievementDraft draft(String title, {String? goalId, LocalDate? on}) {
      return domain_a.AchievementDraft(
        title: title,
        achievedOn: on ?? LocalDate(2026, 11, 18),
        goalId: goalId,
      );
    }

    test('сохраняет и сортирует: новые даты сверху', () async {
      await achievements.save(draft('Старое', on: LocalDate(2026, 10, 1)));
      await achievements.save(draft('Новое', on: LocalDate(2026, 11, 10)));
      final list = await achievements.watchAchievements().first;
      expect(list.map((a) => a.title), ['Новое', 'Старое']);
    });

    test('пустое название не принимается; правка меняет запись', () async {
      expect(() => achievements.save(draft(' ')), throwsArgumentError);
      final id = await achievements.save(draft('Было'));
      await achievements.save(
        domain_a.AchievementDraft(
          id: id,
          title: 'Стало',
          achievedOn: LocalDate(2026, 11, 19),
          note: 'заметка',
        ),
      );
      final item = (await achievements.getAchievement(id))!;
      expect(item.title, 'Стало');
      expect(item.note, 'заметка');
      expect(item.achievedOn, LocalDate(2026, 11, 19));
      expect((await achievements.watchAchievements().first).length, 1);
    });

    test('достижение переживает удаление цели', () async {
      final goalId = await goals.save(const domain.GoalDraft(title: 'Цель'));
      final id = await achievements.save(draft('Из цели', goalId: goalId));

      await goals.softDelete(goalId);
      now = now.add(const Duration(days: 31));
      await goals.purgeDeleted(olderThan: const Duration(days: 30));

      final item = (await achievements.getAchievement(id))!;
      expect(item.goalId, isNull);
      expect(item.title, 'Из цели');
    });

    test('удаление и возврат', () async {
      final id = await achievements.save(draft('X'));
      await achievements.softDelete(id);
      expect(await achievements.getAchievement(id), isNull);
      await achievements.restore(id);
      expect(await achievements.getAchievement(id), isNotNull);
    });
  });
}
