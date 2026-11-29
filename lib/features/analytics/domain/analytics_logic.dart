import 'dart:math' as math;

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';

/// Период для графика и обзора.
enum PeriodKind { week, month }

/// Промежуток дней, обе границы включены.
class DateRange {
  const DateRange(this.start, this.end);

  final LocalDate start;
  final LocalDate end;

  int get days => start.daysUntil(end) + 1;

  bool contains(LocalDate day) => day >= start && day <= end;

  List<LocalDate> get dates => [
        for (var i = 0; i < days; i++) start.addDays(i),
      ];

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// Неделя (пн–вс) или календарный месяц, в который попадает [anchor].
DateRange periodRange(PeriodKind kind, LocalDate anchor) {
  switch (kind) {
    case PeriodKind.week:
      final start = anchor.addDays(1 - anchor.weekday);
      return DateRange(start, start.addDays(6));
    case PeriodKind.month:
      return DateRange(
        LocalDate(anchor.year, anchor.month, 1),
        LocalDate(
          anchor.year,
          anchor.month,
          LocalDate.daysInMonth(anchor.year, anchor.month),
        ),
      );
  }
}

/// Соседний период: [delta] = -1 — прошлый, 1 — следующий.
DateRange shiftPeriod(PeriodKind kind, DateRange range, int delta) {
  switch (kind) {
    case PeriodKind.week:
      return periodRange(kind, range.start.addDays(7 * delta));
    case PeriodKind.month:
      final index = range.start.year * 12 + (range.start.month - 1) + delta;
      final year = index ~/ 12;
      final month = index % 12 + 1;
      return periodRange(kind, LocalDate(year, month, 1));
  }
}

/// Сводка по значениям за период.
class TrackerStats {
  const TrackerStats({
    required this.count,
    required this.sum,
    required this.average,
    required this.min,
    required this.max,
  });

  static const TrackerStats empty = TrackerStats(
    count: 0,
    sum: 0,
    average: null,
    min: null,
    max: null,
  );

  /// Сколько дней с записью.
  final int count;
  final double sum;
  final double? average;
  final double? min;
  final double? max;

  bool get isEmpty => count == 0;

  /// Для «да/нет»: дней с ответом «да» (значения 0 и 1, поэтому это сумма).
  int get yesDays => sum.round();
}

TrackerStats computeStats(Iterable<TrackerEntry> entries, DateRange range) {
  var count = 0;
  var sum = 0.0;
  double? min;
  double? max;
  for (final entry in entries) {
    if (!range.contains(entry.date)) continue;
    count++;
    sum += entry.value;
    min = min == null ? entry.value : math.min(min, entry.value);
    max = max == null ? entry.value : math.max(max, entry.value);
  }
  return TrackerStats(
    count: count,
    sum: sum,
    average: count == 0 ? null : sum / count,
    min: min,
    max: max,
  );
}

/// Сравнение периода с предыдущим такой же длины (неделя с неделей,
/// месяц с месяцем). Без оценок: только разница.
class StatsComparison {
  const StatsComparison({required this.current, required this.previous});

  final TrackerStats current;
  final TrackerStats previous;

  /// Разница средних; null, если в одном из периодов нет записей.
  double? get averageDelta {
    final a = current.average;
    final b = previous.average;
    if (a == null || b == null) return null;
    return a - b;
  }

  /// Разница по числу дней «да» (для показателей «да/нет»).
  int? get yesDaysDelta {
    if (current.isEmpty || previous.isEmpty) return null;
    return current.yesDays - previous.yesDays;
  }
}

StatsComparison compareWithPrevious(
  Iterable<TrackerEntry> entries,
  PeriodKind kind,
  DateRange range,
) {
  final list = entries.toList();
  return StatsComparison(
    current: computeStats(list, range),
    previous: computeStats(list, shiftPeriod(kind, range, -1)),
  );
}

/// Значение на каждый день периода; null — записи нет.
List<double?> dailyValues(Iterable<TrackerEntry> entries, DateRange range) {
  final byDate = <LocalDate, double>{
    for (final entry in entries)
      if (range.contains(entry.date)) entry.date: entry.value,
  };
  return [for (final day in range.dates) byDate[day]];
}

/// Верхняя граница оси графика. Столбики всегда растут от нуля.
double chartMax(Tracker tracker, List<double?> values) {
  switch (tracker.type) {
    case TrackerType.boolean:
      return 1;
    case TrackerType.scale:
      return tracker.maxValue ?? 5;
    case TrackerType.duration:
    case TrackerType.number:
      final top = values.whereType<double>().fold<double>(0, math.max);
      if (top <= 0) return 1;
      return top * 1.15;
  }
}

/// Показатель с итогами за период — строка недельного обзора.
class TrackerSummary {
  const TrackerSummary({
    required this.tracker,
    required this.stats,
    required this.days,
  });

  final Tracker tracker;
  final TrackerStats stats;

  /// Сколько дней в периоде (для «5 из 7 дней»).
  final int days;
}

/// Итоги по активным показателям за период, в порядке сортировки.
List<TrackerSummary> summarizeTrackers(
  Iterable<Tracker> trackers,
  Iterable<TrackerEntry> entries,
  DateRange range,
) {
  final byTracker = <String, List<TrackerEntry>>{};
  for (final entry in entries) {
    byTracker.putIfAbsent(entry.trackerId, () => []).add(entry);
  }
  final active = trackers.where((t) => t.isActive).toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return [
    for (final tracker in active)
      TrackerSummary(
        tracker: tracker,
        stats: computeStats(byTracker[tracker.id] ?? const [], range),
        days: range.days,
      ),
  ];
}
