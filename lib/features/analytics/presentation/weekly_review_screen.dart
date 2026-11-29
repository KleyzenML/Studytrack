import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/domain/weekly_review.dart';
import 'package:studytrack/features/analytics/presentation/analytics_formatting.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/features/analytics/presentation/period_header.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Недельный обзор: что было за неделю — без оценок и «надо больше».
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  const WeeklyReviewScreen({super.key});

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  /// 0 — текущая неделя, -1 — прошлая и так далее.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final range = periodRange(PeriodKind.week, today.addDays(7 * _offset));
    final review = ref.watch(weeklyReviewProvider(range));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsWeeklyReview)),
      body: Column(
        children: [
          PeriodHeader(
            label: periodLabel(context, PeriodKind.week, range),
            previousTooltip: l10n.periodPrevious,
            nextTooltip: l10n.periodNext,
            onPrevious: () => setState(() => _offset--),
            onNext: _offset >= 0 ? null : () => setState(() => _offset++),
          ),
          Expanded(
            child: review.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => StErrorState(
                message: l10n.analyticsLoadError,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(weeklyReviewProvider(range)),
              ),
              data: (data) => data.isEmpty
                  ? StEmptyState(
                      icon: Icons.event_note_outlined,
                      title: l10n.reviewEmptyTitle,
                      message: l10n.reviewEmptyMessage,
                    )
                  : _ReviewBody(review: data),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.review});

  final WeeklyReview review;

  static const int _maxListed = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    List<String> limited(List<String> items) {
      if (items.length <= _maxListed) return items;
      return [
        ...items.take(_maxListed),
        l10n.reviewAndMore(items.length - _maxListed),
      ];
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        StSpacing.screen,
        StSpacing.sm,
        StSpacing.screen,
        StSpacing.xl,
      ),
      children: [
        if (review.hasTrackerData)
          _Section(
            key: const Key('review_trackers'),
            title: l10n.reviewTrackersTitle,
            lines: [
              for (final s in review.summaries)
                _summaryLine(context, s),
            ],
          ),
        if (review.completedTasks.isNotEmpty)
          _Section(
            key: const Key('review_tasks'),
            title: l10n.reviewTasksTitle(review.completedTasks.length),
            lines: limited(review.completedTasks),
          ),
        if (review.milestones.isNotEmpty)
          _Section(
            key: const Key('review_milestones'),
            title: l10n.reviewMilestonesTitle(review.milestones.length),
            lines: limited([
              for (final m in review.milestones)
                l10n.reviewMilestoneLine(m.title, m.goalTitle),
            ]),
          ),
        if (review.achievements.isNotEmpty)
          _Section(
            key: const Key('review_achievements'),
            title: l10n.reviewAchievementsTitle,
            lines: limited(review.achievements),
          ),
        if (review.proudOf.isNotEmpty)
          _Section(
            key: const Key('review_proud'),
            title: l10n.reviewProudTitle,
            lines: limited(review.proudOf),
          ),
        if (review.improve.isNotEmpty)
          _Section(
            key: const Key('review_improve'),
            title: l10n.reviewImproveTitle,
            lines: limited(review.improve),
          ),
      ],
    );
  }

  /// «Сон: в среднем 6,8 ч», «Зарядка: 5 из 7 дней», «Вода: нет записей».
  String _summaryLine(BuildContext context, TrackerSummary summary) {
    final l10n = AppLocalizations.of(context);
    final name = trackerName(l10n, summary.tracker);
    final stats = summary.stats;
    if (stats.isEmpty) return l10n.reviewTrackerNoData(name);
    if (summary.tracker.type == TrackerType.boolean) {
      return l10n.reviewTrackerDays(name, stats.yesDays, summary.days);
    }
    return l10n.reviewTrackerAverage(
      name,
      formatTrackerValue(context, summary.tracker, stats.average!),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines, super.key});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.md),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: StSpacing.sm),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: StSpacing.xs),
                  child: Text('•  $line', style: theme.textTheme.bodyMedium),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
