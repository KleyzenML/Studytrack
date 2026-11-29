import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

abstract class GoalsRepository {
  /// Все не удалённые цели с этапами (без связанных задач).
  Stream<List<Goal>> watchGoals();

  /// Цель с этапами и связанными задачами.
  Future<Goal?> getGoal(String id);

  /// Открытые задачи, которые можно привязать к цели.
  Stream<List<LinkedTask>> watchLinkableTasks();

  /// Сохраняет цель, этапы и привязки задач; возвращает идентификатор.
  /// Пустое название — ArgumentError.
  Future<String> save(GoalDraft draft);

  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<int> purgeDeleted({required Duration olderThan});
}

abstract class AchievementsRepository {
  Stream<List<Achievement>> watchAchievements();
  Future<Achievement?> getAchievement(String id);

  /// Сохраняет достижение; пустое название — ArgumentError.
  Future<String> save(AchievementDraft draft);

  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<int> purgeDeleted({required Duration olderThan});
}
