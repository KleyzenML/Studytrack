import 'dart:async';

import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goals_repository.dart';

/// Цели в памяти для виджет-тестов.
class FakeGoalsRepository implements GoalsRepository {
  FakeGoalsRepository({
    List<Goal> goals = const [],
    List<LinkedTask> linkableTasks = const [],
  }) : _linkable = [...linkableTasks] {
    for (final goal in goals) {
      _goals[goal.id] = goal;
    }
  }

  final _goals = <String, Goal>{};
  final _deleted = <String>{};
  final List<LinkedTask> _linkable;
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  /// Для проверок в тестах.
  List<Goal> get visibleGoals => [
        for (final g in _goals.values)
          if (!_deleted.contains(g.id)) g,
      ];

  /// Задачи, привязанные к целям (id цели -> id задач).
  final linkedIds = <String, List<String>>{};

  void _notify() => _changes.add(null);

  @override
  Stream<List<Goal>> watchGoals() {
    return Stream<List<Goal>>.multi((controller) {
      controller.add(visibleGoals);
      final sub = _changes.stream.listen((_) => controller.add(visibleGoals));
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<Goal?> getGoal(String id) async {
    if (_deleted.contains(id)) return null;
    final goal = _goals[id];
    if (goal == null) return null;
    final ids = linkedIds[id] ?? const <String>[];
    return Goal(
      id: goal.id,
      title: goal.title,
      description: goal.description,
      horizon: goal.horizon,
      deadline: goal.deadline,
      status: goal.status,
      manualProgress: goal.manualProgress,
      milestones: goal.milestones,
      linkedTasks: [
        for (final t in _linkable)
          if (ids.contains(t.id)) t,
      ],
      createdAt: goal.createdAt,
      updatedAt: goal.updatedAt,
    );
  }

  @override
  Stream<List<LinkedTask>> watchLinkableTasks() {
    return Stream<List<LinkedTask>>.value(List.unmodifiable(_linkable));
  }

  @override
  Future<String> save(GoalDraft draft) async {
    if (!draft.isValid) throw ArgumentError('title');
    final id = draft.id ?? 'g${_nextId++}';
    final old = _goals[id];
    final now = DateTime.utc(2026, 11, 20, 12);
    final oldMilestones = {for (final m in old?.milestones ?? <Milestone>[]) m.id: m};
    final milestones = <Milestone>[];
    for (final m in draft.cleanMilestones) {
      final before = m.id == null ? null : oldMilestones[m.id];
      milestones.add(
        Milestone(
          id: before?.id ?? 'm${_nextId++}',
          title: m.title,
          isDone: m.isDone,
          doneAt: m.isDone ? (before?.doneAt ?? now) : null,
        ),
      );
    }
    _goals[id] = Goal(
      id: id,
      title: draft.title.trim(),
      description: draft.description.trim(),
      horizon: draft.horizon,
      deadline: draft.deadline,
      status: draft.status,
      manualProgress: draft.cleanManualProgress,
      milestones: milestones,
      linkedTasks: const [],
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    linkedIds[id] = draft.cleanLinkedTaskIds;
    _notify();
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    _deleted.remove(id);
    _notify();
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async => 0;
}

/// Достижения в памяти для виджет-тестов.
class FakeAchievementsRepository implements AchievementsRepository {
  FakeAchievementsRepository({List<Achievement> items = const []}) {
    for (final a in items) {
      _items[a.id] = a;
    }
  }

  final _items = <String, Achievement>{};
  final _deleted = <String>{};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  List<Achievement> get visibleItems => [
        for (final a in _items.values)
          if (!_deleted.contains(a.id)) a,
      ];

  void _notify() => _changes.add(null);

  @override
  Stream<List<Achievement>> watchAchievements() {
    return Stream<List<Achievement>>.multi((controller) {
      controller.add(visibleItems);
      final sub = _changes.stream.listen((_) => controller.add(visibleItems));
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<Achievement?> getAchievement(String id) async {
    if (_deleted.contains(id)) return null;
    return _items[id];
  }

  @override
  Future<String> save(AchievementDraft draft) async {
    if (!draft.isValid) throw ArgumentError('title');
    final id = draft.id ?? 'a${_nextId++}';
    _items[id] = Achievement(
      id: id,
      title: draft.title.trim(),
      description: draft.description.trim(),
      achievedOn: draft.achievedOn,
      note: draft.note.trim(),
      goalId: draft.goalId,
      createdAt: _items[id]?.createdAt ?? DateTime.utc(2026, 11, 20, 12),
    );
    _notify();
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    _deleted.remove(id);
    _notify();
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async => 0;
}
