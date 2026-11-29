import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_formatting.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/features/analytics/presentation/period_header.dart';
import 'package:studytrack/features/analytics/presentation/widgets/tracker_chart.dart';
import 'package:studytrack/features/analytics/presentation/widgets/tracker_entry_sheet.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Один показатель: график за неделю или месяц, итоги, сравнение с прошлым
/// периодом и история записей с правкой.
class TrackerDetailScreen extends ConsumerStatefulWidget {
  const TrackerDetailScreen({required this.trackerId, super.key});

  final String trackerId;

  @override
  ConsumerState<TrackerDetailScreen> createState() =>
      _TrackerDetailScreenState();
}

class _TrackerDetailScreenState extends ConsumerState<TrackerDetailScreen> {
  PeriodKind _kind = PeriodKind.week;

  /// Любой день внутри показанного периода; null — сегодня.
  LocalDate? _anchor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trackers = ref.watch(trackersProvider);
    final entriesAsync = ref.watch(trackerEntriesProvider(widget.trackerId));
    final today = ref.watch(todayProvider);

    if (trackers.hasError || entriesAsync.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: StErrorState(
          message: l10n.analyticsLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () {
            ref.invalidate(trackersProvider);
            ref.invalidate(trackerEntriesProvider(widget.trackerId));
          },
        ),
      );
    }
    final list = trackers.value;
    final entries = entriesAsync.value;
    if (list == null || entries == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    Tracker? found;
    for (final t in list) {
      if (t.id == widget.trackerId) found = t;
    }
    if (found == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.insights_rounded,
          title: l10n.trackerNotFound,
          message: l10n.trackerNotFoundMessage,
        ),
      );
    }

    final tracker = found;
    final range = periodRange(_kind, _anchor ?? today);
    final values = dailyValues(entries, range);
    final stats = computeStats(entries, range);
    final comparison = compareWithPrevious(entries, _kind, range);
    final name = trackerName(l10n, tracker);
    final inRange = [for (final e in entries) if (range.contains(e.date)) e];

    final labels = <String?>[
      for (final day in range.dates)
        if (_kind == PeriodKind.week)
          weekdayShort(l10n, day.weekday)
        else if (day.day == 1 || day.day % 5 == 0)
          '${day.day}'
        else
          null,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.screen,
          StSpacing.md,
          StSpacing.screen,
          StSpacing.xl,
        ),
        children: [
          SegmentedButton<PeriodKind>(
            key: const Key('period_kind'),
            segments: [
              ButtonSegment(
                value: PeriodKind.week,
                label: Text(l10n.periodWeek, key: const Key('period_week')),
              ),
              ButtonSegment(
                value: PeriodKind.month,
                label: Text(l10n.periodMonth, key: const Key('period_month')),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (selection) =>
                setState(() => _kind = selection.first),
          ),
          const SizedBox(height: StSpacing.sm),
          PeriodHeader(
            label: periodLabel(context, _kind, range),
            previousTooltip: l10n.periodPrevious,
            nextTooltip: l10n.periodNext,
            onPrevious: () => setState(
              () => _anchor = shiftPeriod(_kind, range, -1).start,
            ),
            onNext: range.end >= today
                ? null
                : () => setState(
                      () => _anchor = shiftPeriod(_kind, range, 1).start,
                    ),
          ),
          const SizedBox(height: StSpacing.md),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(StSpacing.lg),
              child: TrackerChart(
                values: values,
                labels: labels,
                maxAxis: chartMax(tracker, values),
                average: tracker.type == TrackerType.boolean ||
                        stats.count < 2
                    ? null
                    : stats.average,
                semanticsLabel: l10n.analyticsChartSemantics(name),
              ),
            ),
          ),
          const SizedBox(height: StSpacing.lg),
          _StatsGrid(tracker: tracker, stats: stats),
          const SizedBox(height: StSpacing.md),
          Text(
            _comparisonText(context, tracker, comparison),
            key: const Key('tracker_comparison'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: StSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.analyticsHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                key: const Key('tracker_add_other_day'),
                onPressed: () => unawaited(_addForOtherDay(tracker, entries)),
                icon: const Icon(Icons.edit_calendar_outlined),
                label: Text(l10n.analyticsAddOtherDay),
              ),
            ],
          ),
          if (inRange.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: StSpacing.lg),
              child: Text(
                l10n.analyticsNoEntriesInPeriod,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            )
          else
            for (final entry in inRange)
              ListTile(
                key: Key('history_${entry.date.toIso()}'),
                contentPadding: EdgeInsets.zero,
                title: Text(formatDueDate(context, entry.date, today)),
                trailing: Text(
                  formatTrackerValue(context, tracker, entry.value),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () => unawaited(
                  showTrackerEntrySheet(
                    context,
                    tracker: tracker,
                    date: entry.date,
                    existing: entry,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addForOtherDay(Tracker tracker, List<TrackerEntry> entries) async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: today.toDateTime(),
      firstDate: today.addDays(-3650).toDateTime(),
      lastDate: today.toDateTime(),
    );
    if (picked == null || !mounted) return;
    final date = LocalDate.fromDateTime(picked);
    TrackerEntry? existing;
    for (final e in entries) {
      if (e.date == date) existing = e;
    }
    await showTrackerEntrySheet(
      context,
      tracker: tracker,
      date: date,
      existing: existing,
    );
  }

  /// Нейтрально, без оценок: только на сколько отличается от прошлого периода.
  String _comparisonText(
    BuildContext context,
    Tracker tracker,
    StatsComparison comparison,
  ) {
    final l10n = AppLocalizations.of(context);
    if (tracker.type == TrackerType.boolean) {
      final delta = comparison.yesDaysDelta;
      if (delta == null) return l10n.analyticsCompareNone;
      if (delta == 0) return l10n.analyticsCompareSame;
      return delta > 0
          ? l10n.analyticsCompareYesMore(delta)
          : l10n.analyticsCompareYesLess(-delta);
    }
    final delta = comparison.averageDelta;
    if (delta == null) return l10n.analyticsCompareNone;
    final text = formatTrackerValue(context, tracker, delta.abs());
    // Разница меньше точности отображения — считаем одинаковой.
    if (delta.abs() < 0.05 || text == formatTrackerValue(context, tracker, 0)) {
      return l10n.analyticsCompareSame;
    }
    return delta > 0
        ? l10n.analyticsCompareMore(text)
        : l10n.analyticsCompareLess(text);
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.tracker, required this.stats});

  final Tracker tracker;
  final TrackerStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String fmt(double? v) =>
        v == null ? '—' : formatTrackerValue(context, tracker, v);

    final tiles = tracker.type == TrackerType.boolean
        ? [
            (l10n.analyticsStatYesDays, stats.isEmpty ? '—' : '${stats.yesDays}'),
            (l10n.analyticsStatEntries, '${stats.count}'),
          ]
        : [
            (l10n.analyticsStatAverage, fmt(stats.average)),
            (l10n.analyticsStatMin, fmt(stats.min)),
            (l10n.analyticsStatMax, fmt(stats.max)),
            (l10n.analyticsStatEntries, '${stats.count}'),
          ];

    return Wrap(
      spacing: StSpacing.sm,
      runSpacing: StSpacing.sm,
      children: [
        for (final (label, value) in tiles)
          SizedBox(
            width: 150,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(StSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: StSpacing.xs),
                    Text(value, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
