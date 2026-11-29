import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/goals/data/achievements_repository_impl.dart';
import 'package:studytrack/features/goals/data/goals_repository_impl.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';
import 'package:studytrack/features/goals/domain/goals_repository.dart';

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return GoalsRepositoryImpl(ref.watch(databaseProvider));
});

final achievementsRepositoryProvider = Provider<AchievementsRepository>((ref) {
  return AchievementsRepositoryImpl(ref.watch(databaseProvider));
});

final allGoalsProvider = StreamProvider<List<Goal>>((ref) {
  return ref.watch(goalsRepositoryProvider).watchGoals();
});

final allAchievementsProvider = StreamProvider<List<Achievement>>((ref) {
  return ref.watch(achievementsRepositoryProvider).watchAchievements();
});

final linkableTasksProvider = StreamProvider<List<LinkedTask>>((ref) {
  return ref.watch(goalsRepositoryProvider).watchLinkableTasks();
});

/// Выбранный фильтр по статусу. null — все цели. По умолчанию — активные.
final goalStatusFilterProvider =
    NotifierProvider<GoalStatusFilter, GoalStatus?>(GoalStatusFilter.new);

class GoalStatusFilter extends Notifier<GoalStatus?> {
  @override
  GoalStatus? build() => GoalStatus.active;

  // Метод, а не сеттер: null здесь — осмысленное значение («все»).
  // ignore: use_setters_to_change_properties
  void select(GoalStatus? status) => state = status;
}

/// Цели выбранного статуса, отсортированные.
final visibleGoalsProvider = Provider<AsyncValue<List<Goal>>>((ref) {
  final status = ref.watch(goalStatusFilterProvider);
  return ref.watch(allGoalsProvider).whenData(
        (goals) => filterGoals(goals, status),
      );
});

/// Лента «Что я уже сделал».
final feedProvider = Provider<AsyncValue<List<FeedItem>>>((ref) {
  final achievements = ref.watch(allAchievementsProvider);
  final goals = ref.watch(allGoalsProvider);
  if (achievements.hasError) {
    return AsyncValue.error(achievements.error!, achievements.stackTrace!);
  }
  if (goals.hasError) {
    return AsyncValue.error(goals.error!, goals.stackTrace!);
  }
  if (!achievements.hasValue || !goals.hasValue) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(buildFeed(achievements.value!, goals.value!));
});
