import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';

void main() {
  test('запись и разбор YYYY-MM-DDTHH:mm', () {
    final time = WallTime(LocalDate(2026, 11, 9), 8 * 60 + 5);
    expect(time.toIso(), '2026-11-09T08:05');
    expect(WallTime.parse('2026-11-09T08:05'), time);
  });

  test('мусор отвергается', () {
    expect(() => WallTime.parse('2026-11-09 08:05'), throwsFormatException);
    expect(() => WallTime.parse('2026-11-09T25:00'), throwsFormatException);
    expect(() => WallTime.parse('2026-11-09T10:61'), throwsFormatException);
    expect(() => WallTime(LocalDate(2026, 1, 1), 24 * 60), throwsArgumentError);
  });

  test('сравнение: сначала дата, потом время', () {
    final a = WallTime.parse('2026-11-09T23:00');
    final b = WallTime.parse('2026-11-10T01:00');
    expect(a.compareTo(b), lessThan(0));
    expect(b.compareTo(a), greaterThan(0));
  });

  test('часы и минуты', () {
    final time = WallTime.parse('2026-11-09T18:45');
    expect(time.hour, 18);
    expect(time.minute, 45);
    expect(time.toDateTime(), DateTime(2026, 11, 9, 18, 45));
  });

  test('withDate сохраняет время суток', () {
    final time = WallTime.parse('2026-11-09T18:45').withDate(LocalDate(2027, 1, 2));
    expect(time.toIso(), '2027-01-02T18:45');
  });
}
