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
import 'package:studytrack/core/widgets/st_section_header.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/home/domain/home_data.dart';
import 'package:studytrack/features/home/presentation/home_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Главная: спокойный обзор «сегодня». Блоки идут по порядку из ТЗ;
/// пустые блоки скрыты, а новому пользователю вместо панели — «С чего начнём?».
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Наступил новый день или прошло время напоминания — пересчитываем.
      ref.read(todayProvider.notifier).refresh();
      ref.read(homeNowProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(homeDataProvider);

    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => StErrorState(
        message: l10n.homeLoadError,
        retryLabel: l10n.actionRetry,
        onRetry: () => ref.invalidate(homeNowProvider),
      ),
      data: (home) => _HomeBody(home: home),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.home});

  final HomeData home;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('home_list'),
      padding: const EdgeInsets.fromLTRB(
        StSpacing.screen,
        StSpacing.md,
        StSpacing.screen,
        StSpacing.xxl,
      ),
      children: [
        _Greeting(home: home),
        const SizedBox(height: StSpacing.xl),
        if (home.isNewUser)
          _Onboarding(today: home.today)
        else ...[
          _TodayBlock(home: home),
          if (home.nextReminder != null) ...[
            const SizedBox(height: StSpacing.xl),
            _ReminderBlock(reminder: home.nextReminder!, today: home.today),
          ],
          const SizedBox(height: StSpacing.xl),
          _QuickActions(today: home.today),
          if (home.scales.isNotEmpty) ...[
            const SizedBox(height: StSpacing.xl),
            _StateBlock(scales: home.scales),
          ],
          if (home.goals.isNotEmpty) ...[
            const SizedBox(height: StSpacing.xl),
            _GoalsBlock(goals: home.goals),
          ],
          if (home.latestAchievement != null) ...[
            const SizedBox(height: StSpacing.xl),
            _AchievementBlock(
              achievement: home.latestAchievement!,
              today: home.today,
            ),
          ],
        ],
      ],
    );
  }
}

// ------------------------------------------------------------- приветствие

class _Greeting extends StatelessWidget {
  const _Greeting({required this.home});

  final HomeData home;

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final greeting = switch (dayPartOf(home.now)) {
      DayPart.morning => l10n.homeGreetingMorning,
      DayPart.afternoon => l10n.homeGreetingAfternoon,
      DayPart.evening => l10n.homeGreetingEvening,
      DayPart.night => l10n.homeGreetingNight,
    };
    final title = home.userName.isEmpty
        ? greeting
        : l10n.homeGreetingWithName(greeting, home.userName);
    final date = _capitalize(
      MaterialLocalizations.of(context).formatFullDate(home.today.toDateTime()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          key: const Key('home_greeting'),
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: StSpacing.xs),
        Text(
          date,
          key: const Key('home_date'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ «С чего начнём?»

class _Onboarding extends StatelessWidget {
  const _Onboarding({required this.today});

  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget action({
      required Key key,
      required IconData icon,
      required String title,
      required String hint,
      required String route,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: StSpacing.sm),
        child: StCard(
          onTap: () => unawaited(context.push(route)),
          child: Row(
            key: key,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: StSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: StSpacing.xs),
                    Text(
                      hint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeOnboardingTitle,
          key: const Key('home_onboarding'),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: StSpacing.xs),
        Text(
          l10n.homeOnboardingMessage,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: StSpacing.lg),
        action(
          key: const Key('home_onboard_task'),
          icon: Icons.check_circle_outline_rounded,
          title: l10n.homeOnboardTask,
          hint: l10n.homeOnboardTaskHint,
          route: AppRoutes.taskNew,
        ),
        action(
          key: const Key('home_onboard_journal'),
          icon: Icons.menu_book_outlined,
          title: l10n.homeOnboardJournal,
          hint: l10n.homeOnboardJournalHint,
          route: AppRoutes.journalNewFree(today),
        ),
        action(
          key: const Key('home_onboard_goal'),
          icon: Icons.flag_outlined,
          title: l10n.homeOnboardGoal,
          hint: l10n.homeOnboardGoalHint,
          route: AppRoutes.goalNew,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- «Сегодня»

class _TodayBlock extends ConsumerWidget {
  const _TodayBlock({required this.home});

  final HomeData home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = home.openTasks.take(kHomeMaxTasks).toList();
    final more = home.openTasks.length - shown.length;

    return StCard(
      key: const Key('home_today'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeTodayTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (home.totalToday > 0)
                Text(
                  l10n.homeTodayCount(home.doneToday, home.totalToday),
                  key: const Key('home_today_count'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: StSpacing.sm),
          if (shown.isEmpty)
            _TodayEmpty(allDone: home.doneToday > 0)
          else
            for (final task in shown)
              _TaskRow(task: task, today: home.today),
          if (more > 0)
            Padding(
              padding: const EdgeInsets.only(top: StSpacing.xs),
              child: TextButton(
                key: const Key('home_today_more'),
                onPressed: () => context.go(AppRoutes.tasks),
                child: Text(l10n.homeTodayMore(more)),
              ),
            ),
        ],
      ),
    );
  }
}

class _TodayEmpty extends StatelessWidget {
  const _TodayEmpty({required this.allDone});

  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          allDone ? l10n.homeTodayAllDone : l10n.homeTodayEmpty,
          key: const Key('home_today_empty'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (!allDone)
          TextButton.icon(
            key: const Key('home_add_task'),
            onPressed: () => unawaited(context.push(AppRoutes.taskNew)),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.homeAddTask),
          ),
      ],
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task, required this.today});

  final HomeTask task;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final due = task.dueDate;
    String? when;
    if (due != null && due < today) {
      when = formatDueDate(context, due, today);
    } else if (task.dueMinutes != null) {
      when = formatMinutes(context, task.dueMinutes!);
    }

    return Row(
      children: [
        IconButton(
          key: Key('home_task_check_${task.id}'),
          tooltip: l10n.homeTaskDone,
          icon: const Icon(Icons.radio_button_unchecked_rounded),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref.read(homeActionsProvider).completeTask(task.id);
            } catch (_) {
              showMessageSnackBar(messenger, l10n.homeActionFailed);
            }
          },
        ),
        Expanded(
          child: InkWell(
            key: Key('home_task_${task.id}'),
            onTap: () => unawaited(context.push(AppRoutes.taskEdit(task.id))),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: StSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  if (when != null) ...[
                    const SizedBox(width: StSpacing.sm),
                    Text(
                      when,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------ ближайшее напоминание

class _ReminderBlock extends StatelessWidget {
  const _ReminderBlock({required this.reminder, required this.today});

  final HomeReminder reminder;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final taskId = reminder.taskId;
    final route = taskId != null
        ? AppRoutes.taskEdit(taskId)
        : AppRoutes.reminderEdit(reminder.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StSectionHeader(l10n.homeNextReminder),
        StCard(
          key: const Key('home_reminder'),
          onTap: () => unawaited(context.push(route)),
          child: Row(
            children: [
              Icon(Icons.alarm_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: StSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: StSpacing.xs),
                    Text(
                      formatWall(context, reminder.when, today),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------- быстрые действия

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.today});

  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget chip(Key key, IconData icon, String label, String route) {
      return ActionChip(
        key: key,
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onPressed: () => unawaited(context.push(route)),
      );
    }

    return Wrap(
      spacing: StSpacing.sm,
      runSpacing: StSpacing.sm,
      children: [
        chip(
          const Key('home_quick_journal'),
          Icons.edit_outlined,
          l10n.homeQuickJournal,
          AppRoutes.journalNewFree(today),
        ),
        chip(
          const Key('home_quick_note'),
          Icons.add_rounded,
          l10n.homeQuickNote,
          AppRoutes.noteNew,
        ),
        chip(
          const Key('home_quick_task'),
          Icons.add_rounded,
          l10n.homeQuickTask,
          AppRoutes.taskNew,
        ),
        chip(
          const Key('home_quick_tracker'),
          Icons.insights_rounded,
          l10n.homeQuickTracker,
          AppRoutes.analytics,
        ),
      ],
    );
  }
}

// ---------------------------------------------------- настроение и энергия

class _StateBlock extends ConsumerWidget {
  const _StateBlock({required this.scales});

  final List<HomeScale> scales;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return StCard(
      key: const Key('home_state'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeStateTitle, style: theme.textTheme.titleMedium),
          for (final scale in scales) ...[
            const SizedBox(height: StSpacing.md),
            Text(
              scale.key == 'mood' ? l10n.homeMood : l10n.homeEnergy,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: StSpacing.xs),
            Wrap(
              spacing: StSpacing.sm,
              children: [
                for (var v = scale.min; v <= scale.max; v++)
                  ChoiceChip(
                    key: Key('home_scale_${scale.key}_$v'),
                    label: Text('$v'),
                    selected: scale.value == v,
                    onSelected: (_) async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await ref
                            .read(homeActionsProvider)
                            .setScale(scale.trackerId, v);
                      } catch (_) {
                        showMessageSnackBar(messenger, l10n.homeActionFailed);
                      }
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- цели

class _GoalsBlock extends StatelessWidget {
  const _GoalsBlock({required this.goals});

  final List<HomeGoal> goals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StSectionHeader(l10n.homeGoalsTitle),
        StCard(
          key: const Key('home_goals'),
          padding: const EdgeInsets.symmetric(
            horizontal: StSpacing.lg,
            vertical: StSpacing.sm,
          ),
          child: Column(
            children: [
              for (final goal in goals)
                InkWell(
                  key: Key('home_goal_${goal.id}'),
                  onTap: () => unawaited(context.push(AppRoutes.goal(goal.id))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: StSpacing.sm),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            value: goal.progress / 100,
                            strokeWidth: 4,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(width: StSpacing.lg),
                        Expanded(
                          child: Text(
                            goal.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          l10n.homeGoalPercent(goal.progress),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- достижение

class _AchievementBlock extends StatelessWidget {
  const _AchievementBlock({required this.achievement, required this.today});

  final HomeAchievement achievement;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StSectionHeader(l10n.homeAchievementTitle),
        StCard(
          key: const Key('home_achievement'),
          onTap: () =>
              unawaited(context.push(AppRoutes.achievement(achievement.id))),
          child: Row(
            children: [
              Icon(Icons.star_rounded, color: theme.colorScheme.tertiary),
              const SizedBox(width: StSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: StSpacing.xs),
                    Text(
                      formatDueDate(context, achievement.date, today),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
