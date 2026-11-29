import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';
import 'package:studytrack/features/goals/presentation/goal_formatting.dart';
import 'package:studytrack/features/goals/presentation/goal_tile.dart';
import 'package:studytrack/features/goals/presentation/goals_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Вкладка «Цели»: две страницы — «Цели» и «Достижения» («Что я уже сделал»).
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() {
      // Кнопка «+» зависит от выбранной страницы.
      if (!_tabs.indexIsChanging && mounted) setState(() {});
    });

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onGoals = _tabs.index == 0;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: const Key('goals_add_button'),
        heroTag: null,
        tooltip: onGoals ? l10n.goalNewAction : l10n.achievementNewAction,
        onPressed: () => unawaited(
          context.push(onGoals ? AppRoutes.goalNew : AppRoutes.achievementNew),
        ),
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(
                key: const Key('goals_tab_goals'),
                text: l10n.goalsTabGoals,
              ),
              Tab(
                key: const Key('goals_tab_achievements'),
                text: l10n.goalsTabAchievements,
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: const [_GoalsPage(), _AchievementsPage()],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalsPage extends ConsumerWidget {
  const _GoalsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(goalStatusFilterProvider);
    final goals = ref.watch(visibleGoalsProvider);
    final all = ref.watch(allGoalsProvider).value ?? const <Goal>[];
    final today = ref.watch(todayProvider);

    Widget chip(String label, GoalStatus? status, String keyName) {
      return ChoiceChip(
        key: Key('goal_filter_$keyName'),
        label: Text(label),
        selected: filter == status,
        onSelected: (_) =>
            ref.read(goalStatusFilterProvider.notifier).select(status),
      );
    }

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: StSpacing.screen,
            vertical: StSpacing.sm,
          ),
          child: Row(
            children: [
              chip(l10n.goalStatusActive, GoalStatus.active, 'active'),
              const SizedBox(width: StSpacing.sm),
              chip(l10n.goalStatusPaused, GoalStatus.paused, 'paused'),
              const SizedBox(width: StSpacing.sm),
              chip(l10n.goalStatusAchieved, GoalStatus.achieved, 'achieved'),
              const SizedBox(width: StSpacing.sm),
              chip(l10n.goalStatusCancelled, GoalStatus.cancelled, 'cancelled'),
              const SizedBox(width: StSpacing.sm),
              chip(l10n.goalFilterAll, null, 'all'),
            ],
          ),
        ),
        Expanded(
          child: goals.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => StErrorState(
              message: l10n.goalsLoadError,
              retryLabel: l10n.actionRetry,
              onRetry: () => ref.invalidate(allGoalsProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return all.isEmpty
                    ? StEmptyState(
                        icon: Icons.flag_rounded,
                        title: l10n.goalsEmptyTitle,
                        message: l10n.goalsEmptyMessage,
                        actionLabel: l10n.goalNewAction,
                        onAction: () =>
                            unawaited(context.push(AppRoutes.goalNew)),
                      )
                    : StEmptyState(
                        icon: Icons.filter_list_off_rounded,
                        title: l10n.goalsEmptyFilteredTitle,
                        message: l10n.goalsEmptyFilteredMessage,
                      );
              }

              final groups = groupByHorizon(items);
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  StSpacing.screen,
                  0,
                  StSpacing.screen,
                  96,
                ),
                children: [
                  for (final entry in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: StSpacing.md,
                        bottom: StSpacing.sm,
                      ),
                      child: Text(
                        horizonSectionLabel(l10n, entry.key),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    for (final goal in entry.value)
                      Padding(
                        key: Key('goal_item_${goal.id}'),
                        padding: const EdgeInsets.only(bottom: StSpacing.sm),
                        child: GoalTile(
                          goal: goal,
                          today: today,
                          onTap: () => unawaited(
                            context.push(AppRoutes.goal(goal.id)),
                          ),
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AchievementsPage extends ConsumerWidget {
  const _AchievementsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final feed = ref.watch(feedProvider);
    final today = ref.watch(todayProvider);

    return feed.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => StErrorState(
        message: l10n.goalsLoadError,
        retryLabel: l10n.actionRetry,
        onRetry: () {
          ref
            ..invalidate(allGoalsProvider)
            ..invalidate(allAchievementsProvider);
        },
      ),
      data: (items) {
        if (items.isEmpty) {
          return StEmptyState(
            icon: Icons.emoji_events_outlined,
            title: l10n.achievementsEmptyTitle,
            message: l10n.achievementsEmptyMessage,
            actionLabel: l10n.achievementNewAction,
            onAction: () =>
                unawaited(context.push(AppRoutes.achievementNew)),
          );
        }

        final rows = <Object>[];
        LocalDate? last;
        for (final item in items) {
          if (item.date != last) {
            rows.add(item.date);
            last = item.date;
          }
          rows.add(item);
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.screen,
            StSpacing.md,
            StSpacing.screen,
            96,
          ),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text(
                l10n.achievementsFeedTitle,
                style: theme.textTheme.titleLarge,
              );
            }
            final row = rows[index - 1];
            if (row is LocalDate) {
              return Padding(
                padding: const EdgeInsets.only(
                  top: StSpacing.lg,
                  bottom: StSpacing.sm,
                ),
                child: Text(
                  formatDueDate(context, row, today),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            final item = row as FeedItem;
            return Padding(
              padding: const EdgeInsets.only(bottom: StSpacing.sm),
              child: switch (item) {
                AchievementFeedItem(:final achievement) => _FeedCard(
                    key: Key('achievement_item_${achievement.id}'),
                    icon: Icons.emoji_events_rounded,
                    title: achievement.title,
                    subtitle: achievement.description.isNotEmpty
                        ? achievement.description
                        : achievement.note,
                    onTap: () => unawaited(
                      context.push(AppRoutes.achievement(achievement.id)),
                    ),
                  ),
                MilestoneFeedItem(
                  :final milestoneTitle,
                  :final goalTitle,
                  :final goalId,
                ) =>
                  _FeedCard(
                    icon: Icons.check_circle_outline_rounded,
                    title: l10n.achievementMilestoneLine(milestoneTitle),
                    subtitle: goalTitle,
                    onTap: () => unawaited(context.push(AppRoutes.goal(goalId))),
                  ),
              },
            );
          },
        );
      },
    );
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: StSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: StSpacing.xs),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
