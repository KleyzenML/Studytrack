import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/planner_logic.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';

/// Режим планировщика (день, неделя, месяц).
final plannerModeProvider = NotifierProvider<PlannerModeController, PlannerMode>(
  PlannerModeController.new,
);

class PlannerModeController extends Notifier<PlannerMode> {
  @override
  PlannerMode build() => PlannerMode.month;

  void select(PlannerMode mode) => state = mode;
}

/// Выбранный день. Все режимы показывают план именно этого дня.
final plannerSelectedProvider =
    NotifierProvider<PlannerSelectedController, LocalDate>(
  PlannerSelectedController.new,
);

class PlannerSelectedController extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.read(todayProvider);

  void select(LocalDate date) => state = date;

  void goToday() => state = ref.read(todayProvider);

  /// Шаг назад или вперёд: на день, неделю или месяц — по режиму.
  void shift(PlannerMode mode, int direction) {
    state = switch (mode) {
      PlannerMode.day => state.addDays(direction),
      PlannerMode.week => state.addDays(7 * direction),
      PlannerMode.month => addMonths(state, direction),
    };
  }
}

/// План выбранного дня.
final dayPlanProvider = Provider<AsyncValue<DayPlan>>((ref) {
  final day = ref.watch(plannerSelectedProvider);
  return ref.watch(allTasksProvider).whenData((tasks) => buildDayPlan(tasks, day));
});

/// Невыполненные задачи по дням — для индикаторов календаря.
final plannerDotsProvider = Provider<Map<LocalDate, int>>((ref) {
  final tasks = ref.watch(allTasksProvider).value ?? const [];
  return {
    for (final entry in activeTasksByDay(tasks).entries)
      entry.key: entry.value.length,
  };
});
