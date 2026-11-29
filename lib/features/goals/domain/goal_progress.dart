import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

/// Прогресс цели в процентах (0..100).
///
/// Правило из спецификации: если есть этапы — доля выполненных; иначе ручной
/// ввод (по умолчанию 0). Привязанные задачи на процент не влияют.
int goalProgress(Goal goal) {
  final milestones = goal.milestones;
  if (milestones.isNotEmpty) {
    final done = milestones.where((m) => m.isDone).length;
    return (done * 100 / milestones.length).round();
  }
  return (goal.manualProgress ?? 0).clamp(0, 100);
}

/// Активная цель, срок которой уже прошёл.
bool isGoalOverdue(Goal goal, LocalDate today) {
  final deadline = goal.deadline;
  return goal.status == GoalStatus.active &&
      deadline != null &&
      deadline < today;
}

/// Сначала цели со сроком (ближайший срок раньше), потом без срока;
/// при равенстве — старые раньше.
int compareGoals(Goal a, Goal b) {
  final da = a.deadline;
  final db = b.deadline;
  if (da != null && db != null) {
    final c = da.compareTo(db);
    if (c != 0) return c;
  } else if (da != null) {
    return -1;
  } else if (db != null) {
    return 1;
  }
  return a.createdAt.compareTo(b.createdAt);
}

/// Цели нужного статуса (null — любого), отсортированные.
List<Goal> filterGoals(Iterable<Goal> goals, GoalStatus? status) {
  return [
    for (final goal in goals)
      if (status == null || goal.status == status) goal,
  ]..sort(compareGoals);
}

/// Цели по горизонтам. Пустые горизонты не попадают в результат.
Map<GoalHorizon, List<Goal>> groupByHorizon(Iterable<Goal> goals) {
  final result = <GoalHorizon, List<Goal>>{};
  for (final horizon in GoalHorizon.values) {
    final items = [
      for (final goal in goals)
        if (goal.horizon == horizon) goal,
    ];
    if (items.isNotEmpty) result[horizon] = items;
  }
  return result;
}

/// Тот же расчёт для черновика (пока цель редактируется и ещё не сохранена).
int draftProgress(GoalDraft draft) {
  final milestones = draft.cleanMilestones;
  if (milestones.isNotEmpty) {
    final done = milestones.where((m) => m.isDone).length;
    return (done * 100 / milestones.length).round();
  }
  return draft.cleanManualProgress ?? 0;
}
