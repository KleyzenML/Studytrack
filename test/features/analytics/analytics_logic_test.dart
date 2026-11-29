import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';

Tracker tracker(
  String id, {
  TrackerType type = TrackerType.number,
  double? min,
  double? max,
  bool active = true,
  int order = 0,
}) =>
    Tracker(
      id: id,
      key: null,
      name: id,
      type: type,
      unit: null,
      minValue: min,
      maxValue: max,
      isBuiltin: false,
      isActive: active,
      sortOrder: order,
    );

TrackerEntry entry(String trackerId, String date, double value) => TrackerEntry(
      id: '$trackerId$date',
      trackerId: trackerId,
      date: LocalDate.parse(date),
      value: value,
    );

void main() {
  group('periodRange', () {
    test('неделя идёт с понедельника по воскресенье', () {
      // 2026-11-25 — среда.
      final week = periodRange(PeriodKind.week, LocalDate.parse('2026-11-25'));
      expect(week.start, LocalDate.parse('2026-11-23'));
      expect(week.end, LocalDate.parse('2026-11-29'));
      expect(week.days, 7);
    });

    test('понедельник и воскресенье остаются в своей неделе', () {
      final mon = periodRange(PeriodKind.week, LocalDate.parse('2026-11-23'));
      final sun = periodRange(PeriodKind.week, LocalDate.parse('2026-11-29'));
      expect(mon, sun);
    });

    test('месяц: обычный и високосный февраль', () {
      final nov = periodRange(PeriodKind.month, LocalDate.parse('2026-11-25'));
      expect(nov.start, LocalDate.parse('2026-11-01'));
      expect(nov.end, LocalDate.parse('2026-11-30'));
      final feb = periodRange(PeriodKind.month, LocalDate.parse('2028-02-10'));
      expect(feb.end, LocalDate.parse('2028-02-29'));
      expect(feb.days, 29);
    });
  });

  group('shiftPeriod', () {
    test('неделя назад и вперёд', () {
      final week = periodRange(PeriodKind.week, LocalDate.parse('2026-11-25'));
      final prev = shiftPeriod(PeriodKind.week, week, -1);
      expect(prev.start, LocalDate.parse('2026-11-16'));
      expect(shiftPeriod(PeriodKind.week, prev, 1), week);
    });

    test('месяц через границу года', () {
      final jan = periodRange(PeriodKind.month, LocalDate.parse('2026-01-15'));
      final dec = shiftPeriod(PeriodKind.month, jan, -1);
      expect(dec.start, LocalDate.parse('2025-12-01'));
      expect(dec.end, LocalDate.parse('2025-12-31'));
      expect(shiftPeriod(PeriodKind.month, dec, 1), jan);
    });
  });

  group('computeStats', () {
    final range = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-29'),
    );

    test('среднее, минимум, максимум и число дней', () {
      final stats = computeStats([
        entry('a', '2026-11-23', 6),
        entry('a', '2026-11-24', 8),
        entry('a', '2026-11-26', 7),
        entry('a', '2026-11-30', 100), // вне периода
        entry('a', '2026-11-22', 100), // вне периода
      ], range);
      expect(stats.count, 3);
      expect(stats.average, 7);
      expect(stats.min, 6);
      expect(stats.max, 8);
    });

    test('без записей среднего нет', () {
      final stats = computeStats(const [], range);
      expect(stats.isEmpty, isTrue);
      expect(stats.average, isNull);
      expect(stats.min, isNull);
    });

    test('«да/нет»: дни с «да» — сумма единиц', () {
      final stats = computeStats([
        entry('a', '2026-11-23', 1),
        entry('a', '2026-11-24', 0),
        entry('a', '2026-11-25', 1),
      ], range);
      expect(stats.yesDays, 2);
      expect(stats.count, 3);
    });
  });

  group('compareWithPrevious', () {
    final week = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-29'),
    );

    test('разница средних с прошлой неделей', () {
      final c = compareWithPrevious([
        entry('a', '2026-11-24', 8),
        entry('a', '2026-11-25', 6),
        entry('a', '2026-11-17', 5),
      ], PeriodKind.week, week);
      expect(c.current.average, 7);
      expect(c.previous.average, 5);
      expect(c.averageDelta, 2);
    });

    test('если в прошлом периоде пусто — сравнивать нечего', () {
      final c = compareWithPrevious([
        entry('a', '2026-11-24', 8),
      ], PeriodKind.week, week);
      expect(c.averageDelta, isNull);
      expect(c.yesDaysDelta, isNull);
    });

    test('«да/нет»: разница в днях с «да»', () {
      final c = compareWithPrevious([
        entry('a', '2026-11-23', 1),
        entry('a', '2026-11-24', 1),
        entry('a', '2026-11-17', 1),
        entry('a', '2026-11-18', 0),
      ], PeriodKind.week, week);
      expect(c.yesDaysDelta, 1);
    });
  });

  test('dailyValues: значение на каждый день, пустые — null', () {
    final range = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-25'),
    );
    final values = dailyValues([
      entry('a', '2026-11-23', 3),
      entry('a', '2026-11-25', 5),
      entry('a', '2026-11-30', 9),
    ], range);
    expect(values, [3, null, 5]);
  });

  group('chartMax', () {
    test('да/нет — 1, шкала — её максимум', () {
      expect(chartMax(tracker('a', type: TrackerType.boolean), [1, 0]), 1);
      expect(
        chartMax(tracker('a', type: TrackerType.scale, min: 1, max: 10), [3]),
        10,
      );
    });

    test('число: чуть выше наибольшего; нет данных — 1', () {
      final t = tracker('a');
      expect(chartMax(t, [2, null, 10]), closeTo(11.5, 1e-9));
      expect(chartMax(t, [null, null]), 1);
      expect(chartMax(t, [0, 0]), 1);
    });
  });

  test('summarizeTrackers: только активные, по порядку, со своими записями', () {
    final range = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-29'),
    );
    final summaries = summarizeTrackers(
      [
        tracker('b', order: 2),
        tracker('off', active: false, order: 0),
        tracker('a', order: 1),
      ],
      [
        entry('a', '2026-11-24', 4),
        entry('a', '2026-11-25', 6),
        entry('off', '2026-11-24', 9),
      ],
      range,
    );
    expect([for (final s in summaries) s.tracker.id], ['a', 'b']);
    expect(summaries.first.stats.average, 5);
    expect(summaries.last.stats.isEmpty, isTrue);
    expect(summaries.first.days, 7);
  });

  group('TrackerDraft', () {
    test('название чистится и обрезается', () {
      expect(TrackerDraft.cleanName('  Чтение   книг '), 'Чтение книг');
      expect(TrackerDraft.cleanName('а' * 100).length, kTrackerNameMax);
    });

    test('пустое название — ошибка', () {
      const draft = TrackerDraft(name: '  ', type: TrackerType.number);
      expect(draft.validate(), TrackerDraftError.nameEmpty);
    });

    test('минимум больше максимума — ошибка', () {
      const draft = TrackerDraft(
        name: 'x',
        type: TrackerType.number,
        minValue: 5,
        maxValue: 1,
      );
      expect(draft.validate(), TrackerDraftError.rangeInvalid);
    });

    test('шкала: целые границы, от 2 до 10 делений', () {
      TrackerDraft scale(double? min, double? max) => TrackerDraft(
            name: 'x',
            type: TrackerType.scale,
            minValue: min,
            maxValue: max,
          );
      expect(scale(1, 5).validate(), isNull);
      expect(scale(1, 10).validate(), isNull);
      expect(scale(1, 11).validate(), TrackerDraftError.scaleRangeInvalid);
      expect(scale(3, 3).validate(), TrackerDraftError.scaleRangeInvalid);
      expect(scale(1, null).validate(), TrackerDraftError.scaleRangeInvalid);
      expect(scale(1, 4.5).validate(), TrackerDraftError.scaleRangeInvalid);
    });

    test('единица: у «да/нет» и длительности её нет', () {
      const number = TrackerDraft(
        name: 'x',
        type: TrackerType.number,
        unit: ' км ',
      );
      expect(number.cleanUnit(), 'км');
      const duration = TrackerDraft(
        name: 'x',
        type: TrackerType.duration,
        unit: 'км',
      );
      expect(duration.cleanUnit(), isNull);
    });
  });

  group('isValidEntryValue', () {
    test('да/нет — только 0 и 1', () {
      final t = tracker('a', type: TrackerType.boolean);
      expect(isValidEntryValue(t, 1), isTrue);
      expect(isValidEntryValue(t, 0), isTrue);
      expect(isValidEntryValue(t, 0.5), isFalse);
      expect(isValidEntryValue(t, 2), isFalse);
    });

    test('шкала: целое в границах', () {
      final t = tracker('a', type: TrackerType.scale, min: 1, max: 5);
      expect(isValidEntryValue(t, 3), isTrue);
      expect(isValidEntryValue(t, 3.5), isFalse);
      expect(isValidEntryValue(t, 0), isFalse);
      expect(isValidEntryValue(t, 6), isFalse);
    });

    test('длительность: целые минуты, не отрицательные, не больше максимума', () {
      final t = tracker('a', type: TrackerType.duration, min: 0, max: 1440);
      expect(isValidEntryValue(t, 90), isTrue);
      expect(isValidEntryValue(t, 90.5), isFalse);
      expect(isValidEntryValue(t, -1), isFalse);
      expect(isValidEntryValue(t, 1441), isFalse);
    });

    test('число: границы, а без границ — любое конечное', () {
      final bounded = tracker('a', min: 0, max: 24);
      expect(isValidEntryValue(bounded, 7.5), isTrue);
      expect(isValidEntryValue(bounded, 25), isFalse);
      final free = tracker('b');
      expect(isValidEntryValue(free, -3.2), isTrue);
      expect(isValidEntryValue(free, double.nan), isFalse);
      expect(isValidEntryValue(free, double.infinity), isFalse);
    });
  });
}
