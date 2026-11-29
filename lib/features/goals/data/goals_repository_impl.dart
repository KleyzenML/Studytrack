import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/uuid.dart';
// Классы базы называются так же (Goal, Achievement), поэтому доменные типы
// подключены с приставкой domain.
import 'package:studytrack/features/goals/domain/goal.dart' as domain;
import 'package:studytrack/features/goals/domain/goals_repository.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  GoalsRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  domain.Milestone _milestone(GoalMilestone row) {
    return domain.Milestone(
      id: row.id,
      title: row.title,
      isDone: row.isDone,
      doneAt: row.doneAt == null ? null : _fromMs(row.doneAt!),
    );
  }

  domain.Goal _goal(
    Goal row,
    List<domain.Milestone> milestones, [
    List<domain.LinkedTask> linked = const [],
  ]) {
    return domain.Goal(
      id: row.id,
      title: row.title,
      description: row.description,
      horizon: domain.GoalHorizon.fromCode(row.horizon),
      deadline: row.deadline == null ? null : LocalDate.parse(row.deadline!),
      status: domain.GoalStatus.fromCode(row.status),
      manualProgress: row.manualProgress,
      milestones: milestones,
      linkedTasks: linked,
      createdAt: _fromMs(row.createdAt),
      updatedAt: _fromMs(row.updatedAt),
    );
  }

  @override
  Stream<List<domain.Goal>> watchGoals() {
    final query = _db.select(_db.goals).join([
      leftOuterJoin(
        _db.goalMilestones,
        _db.goalMilestones.goalId.equalsExp(_db.goals.id),
      ),
    ])
      ..where(_db.goals.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(_db.goalMilestones.sortOrder)]);

    return query.watch().map((rows) {
      final goals = <String, Goal>{};
      final milestones = <String, List<domain.Milestone>>{};
      for (final row in rows) {
        final goal = row.readTable(_db.goals);
        goals[goal.id] = goal;
        final list = milestones.putIfAbsent(goal.id, () => <domain.Milestone>[]);
        final milestone = row.readTableOrNull(_db.goalMilestones);
        if (milestone != null) list.add(_milestone(milestone));
      }
      return [
        for (final goal in goals.values) _goal(goal, milestones[goal.id]!),
      ];
    });
  }

  @override
  Future<domain.Goal?> getGoal(String id) async {
    final row = await (_db.select(_db.goals)
          ..where((g) => g.id.equals(id) & g.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;

    final milestoneRows = await (_db.select(_db.goalMilestones)
          ..where((m) => m.goalId.equals(id))
          ..orderBy([(m) => OrderingTerm.asc(m.sortOrder)]))
        .get();

    final linkedQuery = _db.select(_db.goalTasks).join([
      innerJoin(_db.tasks, _db.tasks.id.equalsExp(_db.goalTasks.taskId)),
    ])
      ..where(_db.goalTasks.goalId.equals(id) & _db.tasks.deletedAt.isNull());
    final linked = [
      for (final r in await linkedQuery.get())
        domain.LinkedTask(
          id: r.readTable(_db.tasks).id,
          title: r.readTable(_db.tasks).title,
          isDone: r.readTable(_db.tasks).status == 'done',
        ),
    ];

    return _goal(row, [for (final m in milestoneRows) _milestone(m)], linked);
  }

  @override
  Stream<List<domain.LinkedTask>> watchLinkableTasks() {
    final query = _db.select(_db.tasks)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            t.parentId.isNull() &
            t.status.equals('todo'),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.title)]);
    return query.watch().map(
          (rows) => [
            for (final t in rows)
              domain.LinkedTask(id: t.id, title: t.title, isDone: false),
          ],
        );
  }

  @override
  Future<String> save(domain.GoalDraft draft) async {
    final title = draft.title.trim();
    if (title.isEmpty) throw ArgumentError('Название цели не может быть пустым');

    final id = draft.id ?? newId();
    final now = _nowMs();
    final deadline = draft.deadline?.toIso();
    final description = draft.description.trim();
    final manual = draft.cleanManualProgress;

    await _db.transaction(() async {
      final existing = await (_db.select(_db.goals)
            ..where((g) => g.id.equals(id)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.goals).insert(
              GoalsCompanion.insert(
                id: id,
                title: title,
                description: Value(description),
                horizon: draft.horizon.code,
                deadline: Value(deadline),
                status: Value(draft.status.code),
                manualProgress: Value(manual),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
          GoalsCompanion(
            title: Value(title),
            description: Value(description),
            horizon: Value(draft.horizon.code),
            deadline: Value(deadline),
            status: Value(draft.status.code),
            manualProgress: Value(manual),
            updatedAt: Value(now),
          ),
        );
      }

      // Этапы: сохраняем id (и время выполнения) у тех, что остались.
      final old = {
        for (final m in await (_db.select(_db.goalMilestones)
              ..where((m) => m.goalId.equals(id)))
            .get())
          m.id: m,
      };
      final kept = <String>{};
      final milestones = draft.cleanMilestones;
      for (var i = 0; i < milestones.length; i++) {
        final m = milestones[i];
        final before = m.id == null ? null : old[m.id];
        final milestoneId = before?.id ?? newId();
        kept.add(milestoneId);

        // Время выполнения: новое при отметке, прежнее — если отметка не менялась.
        final int? doneAt;
        if (!m.isDone) {
          doneAt = null;
        } else if (before != null && before.isDone && before.doneAt != null) {
          doneAt = before.doneAt;
        } else {
          doneAt = now;
        }

        await _db.into(_db.goalMilestones).insertOnConflictUpdate(
              GoalMilestonesCompanion(
                id: Value(milestoneId),
                goalId: Value(id),
                title: Value(m.title),
                isDone: Value(m.isDone),
                sortOrder: Value(i),
                doneAt: Value(doneAt),
              ),
            );
      }
      await (_db.delete(_db.goalMilestones)
            ..where((m) => m.goalId.equals(id) & m.id.isIn(kept).not()))
          .go();

      // Привязки задач: заменяем целиком (сами задачи не трогаем).
      await (_db.delete(_db.goalTasks)..where((l) => l.goalId.equals(id))).go();
      for (final taskId in draft.cleanLinkedTaskIds) {
        await _db.into(_db.goalTasks).insert(
              GoalTasksCompanion.insert(goalId: id, taskId: taskId),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(_db.goals)..where((g) => g.id.equals(id)))
        .write(GoalsCompanion(deletedAt: Value<int?>(_nowMs())));
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(_db.goals)..where((g) => g.id.equals(id)))
        .write(const GoalsCompanion(deletedAt: Value<int?>(null)));
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async {
    final cutoff = _clock().toUtc().subtract(olderThan).millisecondsSinceEpoch;
    // Этапы и привязки удаляются каскадом, достижения теряют ссылку (SET NULL).
    return (_db.delete(_db.goals)
          ..where((g) => g.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}
