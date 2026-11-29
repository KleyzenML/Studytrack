import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/tasks/domain/planner_logic.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/presentation/planner/plan_time_sheet.dart';
import 'package:studytrack/features/tasks/presentation/planner/planner_providers.dart';
import 'package:studytrack/features/tasks/presentation/task_formatting.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';

/// Планировщик: календарь (день, неделя, месяц) и план выбранного дня.
class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  /// Первый день недели по правилам языка: 1 — понедельник … 7 — воскресенье.
  static int weekStartOf(BuildContext context) {
    final index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return index == 0 ? 7 : index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(plannerModeProvider);
    final selected = ref.watch(plannerSelectedProvider);
    final today = ref.watch(todayProvider);
    final weekStart = weekStartOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plannerTitle),
        actions: [
          TextButton(
            key: const Key('planner_today_button'),
            onPressed: () =>
                ref.read(plannerSelectedProvider.notifier).goToday(),
            child: Text(l10n.dueToday),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.tasksNewAction,
        onPressed: () => unawaited(
          context.push('${AppRoutes.taskNew}?date=${selected.toIso()}'),
        ),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.screen,
          StSpacing.sm,
          StSpacing.screen,
          96,
        ),
        children: [
          SegmentedButton<PlannerMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PlannerMode.day,
                label: Text(l10n.plannerModeDay),
              ),
              ButtonSegment(
                value: PlannerMode.week,
                label: Text(l10n.plannerModeWeek),
              ),
              ButtonSegment(
                value: PlannerMode.month,
                label: Text(l10n.plannerModeMonth),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (value) =>
                ref.read(plannerModeProvider.notifier).select(value.first),
          ),
          const SizedBox(height: StSpacing.md),
          _Header(mode: mode, selected: selected, weekStart: weekStart),
          const SizedBox(height: StSpacing.sm),
          switch (mode) {
            PlannerMode.month => _MonthGrid(
                selected: selected,
                today: today,
                weekStart: weekStart,
              ),
            PlannerMode.week => _WeekStrip(
                selected: selected,
                today: today,
                weekStart: weekStart,
              ),
            PlannerMode.day => const SizedBox.shrink(),
          },
          const SizedBox(height: StSpacing.lg),
          const _DayPlanView(),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.mode,
    required this.selected,
    required this.weekStart,
  });

  final PlannerMode mode;
  final LocalDate selected;
  final int weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);

    final title = switch (mode) {
      PlannerMode.month => material.formatMonthYear(selected.toDateTime()),
      PlannerMode.week => () {
          final days = weekDays(selected, weekStart: weekStart);
          return '${material.formatShortMonthDay(days.first.toDateTime())} – '
              '${material.formatShortMonthDay(days.last.toDateTime())}';
        }(),
      PlannerMode.day => material.formatFullDate(selected.toDateTime()),
    };

    return Row(
      children: [
        IconButton(
          key: const Key('planner_prev'),
          tooltip: l10n.plannerPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () =>
              ref.read(plannerSelectedProvider.notifier).shift(mode, -1),
        ),
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          key: const Key('planner_next'),
          tooltip: l10n.plannerNext,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: () =>
              ref.read(plannerSelectedProvider.notifier).shift(mode, 1),
        ),
      ],
    );
  }
}

class _MonthGrid extends ConsumerWidget {
  const _MonthGrid({
    required this.selected,
    required this.today,
    required this.weekStart,
  });

  final LocalDate selected;
  final LocalDate today;
  final int weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dots = ref.watch(plannerDotsProvider);
    final days = monthGrid(selected.year, selected.month, weekStart: weekStart);

    return Column(
      children: [
        _WeekdayRow(weekStart: weekStart),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 0.95,
          children: [
            for (final day in days)
              _DayCell(
                key: Key('day_${day.toIso()}'),
                day: day,
                count: dots[day] ?? 0,
                isSelected: day == selected,
                isToday: day == today,
                isOutside: day.month != selected.month,
                label: _semanticLabel(context, l10n, day, dots[day] ?? 0),
                onTap: () =>
                    ref.read(plannerSelectedProvider.notifier).select(day),
              ),
          ],
        ),
      ],
    );
  }
}

String _semanticLabel(
  BuildContext context,
  AppLocalizations l10n,
  LocalDate day,
  int count,
) {
  final date = MaterialLocalizations.of(context).formatFullDate(day.toDateTime());
  return '$date, ${l10n.plannerTaskCount(count)}';
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.weekStart});

  final int weekStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Center(
                child: Text(
                  weekdayShort(l10n, (weekStart - 1 + i) % 7 + 1),
                  style: style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({
    required this.selected,
    required this.today,
    required this.weekStart,
  });

  final LocalDate selected;
  final LocalDate today;
  final int weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dots = ref.watch(plannerDotsProvider);
    final days = weekDays(selected, weekStart: weekStart);

    return Column(
      children: [
        _WeekdayRow(weekStart: weekStart),
        SizedBox(
          height: 72,
          child: Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _DayCell(
                    key: Key('day_${day.toIso()}'),
                    day: day,
                    count: dots[day] ?? 0,
                    isSelected: day == selected,
                    isToday: day == today,
                    isOutside: false,
                    label: _semanticLabel(context, l10n, day, dots[day] ?? 0),
                    onTap: () =>
                        ref.read(plannerSelectedProvider.notifier).select(day),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Клетка дня: число и до трёх точек по количеству задач.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.count,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    required this.label,
    required this.onTap,
    super.key,
  });

  final LocalDate day;
  final int count;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Color? background = isSelected ? scheme.primary : null;
    final textColor = isSelected
        ? scheme.onPrimary
        : isOutside
            ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
            : scheme.onSurface;
    final dotColor = isSelected ? scheme.onPrimary : scheme.primary;

    return Semantics(
      label: label,
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: background ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isToday && !isSelected
                ? BorderSide(color: scheme.primary, width: 1.5)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: textColor,
                    fontWeight: isToday ? FontWeight.w700 : null,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < (count > 3 ? 3 : count); i++)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// План выбранного дня: со временем, без времени, выполненные.
class _DayPlanView extends ConsumerWidget {
  const _DayPlanView();

  Future<void> _toggle(BuildContext context, WidgetRef ref, Task task) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(tasksRepositoryProvider);
    try {
      if (task.isTodo) {
        await repository.setStatus(task.id, TaskStatus.done);
        showUndoSnackBar(
          messenger,
          message: l10n.taskCompleted,
          actionLabel: l10n.actionUndo,
          onUndo: () =>
              unawaited(repository.setStatus(task.id, TaskStatus.todo)),
        );
      } else {
        await repository.setStatus(task.id, TaskStatus.todo);
      }
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  Future<void> _editSlot(BuildContext context, WidgetRef ref, Task task) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(tasksRepositoryProvider);

    final choice = await showPlanTimeSheet(context, task: task);
    if (choice == null) return;
    try {
      await repository.setSchedule(
        task.id,
        dueMinutes: choice.dueMinutes,
        durationMin: choice.durationMin,
      );
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = ref.watch(plannerSelectedProvider);
    final today = ref.watch(todayProvider);
    final plan = ref.watch(dayPlanProvider);

    return plan.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(StSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => StErrorState(
        message: l10n.tasksLoadError,
        retryLabel: l10n.actionRetry,
        onRetry: () => ref.invalidate(allTasksProvider),
      ),
      data: (data) {
        Widget section(String title, List<Widget> children) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: StSpacing.md,
                  bottom: StSpacing.sm,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              ...children,
            ],
          );
        }

        Widget row(Task task) => _PlanRow(
              key: ValueKey('plan_${task.id}'),
              task: task,
              isConflict: data.conflictIds.contains(task.id),
              onOpen: () =>
                  unawaited(context.push(AppRoutes.taskEdit(task.id))),
              onToggle: () => unawaited(_toggle(context, ref, task)),
              onEditSlot: () => unawaited(_editSlot(context, ref, task)),
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.plannerDayPlan(formatDueDate(context, selected, today)),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (data.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: StSpacing.xl),
                child: Text(
                  l10n.plannerNothingPlanned,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (data.timed.isNotEmpty)
              section(l10n.plannerSectionTimed, [for (final t in data.timed) row(t)]),
            if (data.untimed.isNotEmpty)
              section(
                l10n.plannerSectionUntimed,
                [for (final t in data.untimed) row(t)],
              ),
            if (data.done.isNotEmpty)
              section(l10n.tasksTabDone, [for (final t in data.done) row(t)]),
          ],
        );
      },
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.task,
    required this.isConflict,
    required this.onOpen,
    required this.onToggle,
    required this.onEditSlot,
    super.key,
  });

  final Task task;
  final bool isConflict;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  final VoidCallback onEditSlot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final start = task.dueMinutes;
    final duration = task.plannedDurationMin;
    final timeText = start == null
        ? l10n.plannerSetTime
        : duration == null
            ? formatMinutes(context, start)
            : '${formatMinutes(context, start)}–'
                '${formatMinutes(context, endMinutes(start, duration) % (24 * 60))}';

    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.sm),
      child: StCard(
        onTap: onOpen,
        padding: const EdgeInsets.fromLTRB(
          StSpacing.xs,
          StSpacing.xs,
          StSpacing.sm,
          StSpacing.xs,
        ),
        child: Row(
          children: [
            IconButton(
              key: Key('plan_toggle_${task.id}'),
              tooltip: task.isDone ? l10n.taskReopenTooltip : l10n.taskDoneTooltip,
              icon: Icon(
                task.isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: task.isDone ? scheme.primary : scheme.onSurfaceVariant,
              ),
              onPressed: onToggle,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      decoration:
                          task.isDone ? TextDecoration.lineThrough : null,
                      color: task.isDone ? scheme.onSurfaceVariant : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isConflict)
                    Padding(
                      padding: const EdgeInsets.only(top: StSpacing.xs),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: StSpacing.xs),
                          Flexible(
                            child: Text(l10n.plannerOverlap, style: muted),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (!task.isDone)
              TextButton(
                key: Key('plan_time_${task.id}'),
                onPressed: onEditSlot,
                child: Text(timeText),
              ),
          ],
        ),
      ),
    );
  }
}
