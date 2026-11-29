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
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_formatting.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/features/analytics/presentation/widgets/tracker_chart.dart';
import 'package:studytrack/features/analytics/presentation/widgets/tracker_entry_sheet.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Аналитика: выбранные показатели, значение за сегодня, неделя в миниатюре.
/// Открывается из бокового меню, поэтому имеет свою верхнюю панель.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trackers = ref.watch(trackersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuAnalytics),
        actions: [
          IconButton(
            key: const Key('analytics_review_button'),
            tooltip: l10n.analyticsWeeklyReview,
            icon: const Icon(Icons.event_note_outlined),
            onPressed: () => unawaited(context.push(AppRoutes.weeklyReview)),
          ),
          IconButton(
            key: const Key('analytics_manage_button'),
            tooltip: l10n.analyticsManage,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => unawaited(context.push(AppRoutes.trackers)),
          ),
        ],
      ),
      body: trackers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => StErrorState(
          message: l10n.analyticsLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(trackersProvider),
        ),
        data: (all) {
          final active = all.where((t) => t.isActive).toList();
          if (active.isEmpty) {
            return StEmptyState(
              icon: Icons.insights_rounded,
              title: l10n.analyticsEmptyTitle,
              message: l10n.analyticsEmptyMessage,
              actionLabel: l10n.analyticsChooseTrackers,
              onAction: () => unawaited(context.push(AppRoutes.trackers)),
            );
          }
          return _Overview(trackers: active);
        },
      ),
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.trackers});

  final List<Tracker> trackers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final week = DateRange(today.addDays(-6), today);
    final entries = ref.watch(entriesInProvider(week)).value ?? const [];
    final suggestions =
        ref.watch(journalSuggestionsProvider(today)).value ?? const {};

    final byTracker = <String, List<TrackerEntry>>{};
    for (final entry in entries) {
      byTracker.putIfAbsent(entry.trackerId, () => []).add(entry);
    }

    // Подсказка из дневника — только если за сегодня значения ещё нет.
    final offers = <(Tracker, double)>[];
    for (final tracker in trackers) {
      final key = tracker.key;
      if (key == null) continue;
      final value = suggestions[key];
      if (value == null) continue;
      final hasToday = (byTracker[tracker.id] ?? const [])
          .any((e) => e.date == today);
      if (!hasToday) offers.add((tracker, value));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        StSpacing.screen,
        StSpacing.md,
        StSpacing.screen,
        StSpacing.xl,
      ),
      children: [
        for (final (tracker, value) in offers)
          Padding(
            padding: const EdgeInsets.only(bottom: StSpacing.sm),
            child: _SuggestionCard(
              tracker: tracker,
              value: value,
              today: today,
            ),
          ),
        for (final tracker in trackers)
          Padding(
            padding: const EdgeInsets.only(bottom: StSpacing.sm),
            child: _TrackerCard(
              tracker: tracker,
              entries: byTracker[tracker.id] ?? const [],
              today: today,
              week: week,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: StSpacing.md),
          child: OutlinedButton.icon(
            key: const Key('analytics_open_review'),
            onPressed: () => unawaited(context.push(AppRoutes.weeklyReview)),
            icon: const Icon(Icons.event_note_outlined),
            label: Text(l10n.analyticsWeeklyReview),
          ),
        ),
      ],
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.tracker,
    required this.value,
    required this.today,
  });

  final Tracker tracker;
  final double value;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(StSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.analyticsSuggestion(
                  trackerName(l10n, tracker),
                  formatTrackerValue(context, tracker, value),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: StSpacing.md),
            TextButton(
              key: Key('analytics_suggestion_${tracker.id}'),
              onPressed: () => unawaited(
                showTrackerEntrySheet(
                  context,
                  tracker: tracker,
                  date: today,
                  prefill: value,
                ),
              ),
              child: Text(l10n.analyticsSuggestionConfirm),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackerCard extends StatelessWidget {
  const _TrackerCard({
    required this.tracker,
    required this.entries,
    required this.today,
    required this.week,
  });

  final Tracker tracker;
  final List<TrackerEntry> entries;
  final LocalDate today;
  final DateRange week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    TrackerEntry? todayEntry;
    for (final entry in entries) {
      if (entry.date == today) todayEntry = entry;
    }
    final values = dailyValues(entries, week);
    final stats = computeStats(entries, week);

    final todayText = todayEntry == null
        ? l10n.analyticsNoEntryToday
        : formatTrackerValue(context, tracker, todayEntry.value);
    final weekText = stats.isEmpty
        ? null
        : tracker.type == TrackerType.boolean
            ? l10n.analyticsYesDays(stats.yesDays, stats.count)
            : l10n.analyticsWeekAverage(
                formatTrackerValue(context, tracker, stats.average!),
              );

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('analytics_card_${tracker.id}'),
        onTap: () => unawaited(context.push(AppRoutes.tracker(tracker.id))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.lg,
            StSpacing.md,
            StSpacing.sm,
            StSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trackerName(l10n, tracker),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: StSpacing.xs),
                        Text(
                          todayText,
                          key: Key('analytics_today_${tracker.id}'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: todayEntry == null
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    key: Key('analytics_enter_${tracker.id}'),
                    tooltip: todayEntry == null
                        ? l10n.analyticsAddEntry
                        : l10n.analyticsEditEntry,
                    icon: Icon(
                      todayEntry == null
                          ? Icons.add_rounded
                          : Icons.edit_outlined,
                    ),
                    onPressed: () => unawaited(
                      showTrackerEntrySheet(
                        context,
                        tracker: tracker,
                        date: today,
                        existing: todayEntry,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: StSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: StSpacing.md),
                child: TrackerChart(
                  compact: true,
                  values: values,
                  labels: List<String?>.filled(values.length, null),
                  maxAxis: chartMax(tracker, values),
                  semanticsLabel: l10n.analyticsChartSemantics(
                    trackerName(l10n, tracker),
                  ),
                ),
              ),
              if (weekText != null) ...[
                const SizedBox(height: StSpacing.xs),
                Text(
                  weekText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
