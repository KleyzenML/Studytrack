import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';
import 'package:studytrack/features/goals/presentation/goals_providers.dart';
import 'package:studytrack/features/home/domain/home_data.dart';
import 'package:studytrack/features/home/presentation/home_providers.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';
import 'package:studytrack/features/notes/presentation/notes_providers.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminder_schedule.dart';
import 'package:studytrack/features/reminders/presentation/reminders_providers.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/task_query.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';

/// Собирает данные главного экрана из данных модулей. Чистая функция:
/// без базы и без экранов, поэтому её легко проверять тестами.
HomeData buildHomeData({
  required DateTime now,
  required LocalDate today,
  required String userName,
  required Iterable<Task> tasks,
  required Iterable<Reminder> reminders,
  required Iterable<Goal> goals,
  required Iterable<Achievement> achievements,
  required Iterable<Tracker> trackers,
  required Iterable<TrackerEntry> todayEntries,
  required int notesCount,
  required int journalCount,
}) {
  // Задачи: на сегодня и просроченные — «к выполнению сегодня».
  final sections = sectionizeTasks(tasks, today);
  final open = [
    for (final task in [...sections.overdue, ...sections.today])
      HomeTask(
        id: task.id,
        title: task.title,
        dueDate: task.dueDate,
        dueMinutes: task.dueMinutes,
      ),
  ];

  // Ближайшее напоминание среди включённых; повторяющиеся — по следующему
  // срабатыванию.
  HomeReminder? next;
  for (final reminder in reminders) {
    if (!reminder.isLive) continue;
    final times = upcomingOccurrences(
      reminder.remindAt,
      reminder.repeat,
      now,
      count: 1,
    );
    if (times.isEmpty) continue;
    final when = times.first;
    if (next == null || when.compareTo(next.when) < 0) {
      next = HomeReminder(
        id: reminder.id,
        title: reminder.title,
        when: when,
        taskId: reminder.taskId,
      );
    }
  }

  // Настроение и энергия — только если эти показатели включены.
  final scales = <HomeScale>[];
  for (final key in const ['mood', 'energy']) {
    for (final tracker in trackers) {
      if (tracker.key != key || !tracker.isActive) continue;
      double? value;
      for (final entry in todayEntries) {
        if (entry.trackerId == tracker.id && entry.date == today) {
          value = entry.value;
        }
      }
      scales.add(
        HomeScale(
          trackerId: tracker.id,
          key: key,
          min: (tracker.minValue ?? 1).round(),
          max: (tracker.maxValue ?? 5).round(),
          value: value?.round(),
        ),
      );
    }
  }

  // Активные цели: ближайший срок первым, не больше трёх.
  final activeGoals = [
    for (final goal in goals)
      if (goal.status == GoalStatus.active) goal,
  ]..sort(compareGoals);
  final homeGoals = [
    for (final goal in activeGoals.take(kHomeMaxGoals))
      HomeGoal(id: goal.id, title: goal.title, progress: goalProgress(goal)),
  ];

  // Последнее достижение: самое позднее по дате, при равенстве — созданное позже.
  Achievement? latest;
  for (final achievement in achievements) {
    if (latest == null) {
      latest = achievement;
      continue;
    }
    final byDate = achievement.achievedOn.compareTo(latest.achievedOn);
    if (byDate > 0 ||
        (byDate == 0 && achievement.createdAt.isAfter(latest.createdAt))) {
      latest = achievement;
    }
  }

  final tasksList = tasks.toList();
  final isNewUser = tasksList.isEmpty &&
      reminders.isEmpty &&
      goals.isEmpty &&
      achievements.isEmpty &&
      notesCount == 0 &&
      journalCount == 0 &&
      !trackers.any((t) => t.isActive);

  return HomeData(
    now: now,
    today: today,
    userName: userName.trim(),
    isNewUser: isNewUser,
    openTasks: open,
    doneToday: sections.doneToday.length,
    nextReminder: next,
    scales: scales,
    goals: homeGoals,
    latestAchievement: latest == null
        ? null
        : HomeAchievement(
            id: latest.id,
            title: latest.title,
            date: latest.achievedOn,
          ),
  );
}

/// Данные главного экрана из реальных поставщиков данных приложения.
final appHomeDataProvider = Provider<AsyncValue<HomeData>>((ref) {
  final now = ref.watch(homeNowProvider);
  final today = ref.watch(todayProvider);
  final userName = ref.watch(settingsControllerProvider.select((p) => p.userName));

  final tasks = ref.watch(allTasksProvider);
  final reminders = ref.watch(allRemindersProvider);
  final goals = ref.watch(allGoalsProvider);
  final achievements = ref.watch(allAchievementsProvider);
  final trackers = ref.watch(trackersProvider);
  final entries = ref.watch(entriesInProvider(DateRange(today, today)));
  final notes = ref.watch(allNotesProvider);
  final journal = ref.watch(allJournalEntriesProvider);

  final all = <AsyncValue<Object?>>[
    tasks,
    reminders,
    goals,
    achievements,
    trackers,
    entries,
    notes,
    journal,
  ];
  for (final value in all) {
    if (value.hasError) {
      return AsyncValue.error(value.error!, value.stackTrace ?? StackTrace.empty);
    }
  }
  if (all.any((v) => !v.hasValue)) return const AsyncValue.loading();

  return AsyncValue.data(
    buildHomeData(
      now: now,
      today: today,
      userName: userName,
      tasks: tasks.requireValue,
      reminders: reminders.requireValue,
      goals: goals.requireValue,
      achievements: achievements.requireValue,
      trackers: trackers.requireValue,
      todayEntries: entries.requireValue,
      notesCount: notes.requireValue.length,
      journalCount: journal.requireValue.length,
    ),
  );
});

/// Действия главного экрана поверх репозиториев модулей.
class AppHomeActions implements HomeActions {
  AppHomeActions(this._ref);

  final Ref _ref;

  @override
  Future<void> completeTask(String taskId) async {
    await _ref.read(tasksRepositoryProvider).setStatus(taskId, TaskStatus.done);
  }

  @override
  Future<void> setScale(String trackerId, int value) {
    return _ref
        .read(analyticsRepositoryProvider)
        .setEntry(trackerId, _ref.read(todayProvider), value.toDouble());
  }
}

final appHomeActionsProvider = Provider<HomeActions>(AppHomeActions.new);
