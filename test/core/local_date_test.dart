import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';

void main() {
  test('разбор и запись формата YYYY-MM-DD', () {
    final date = LocalDate.parse('2026-02-09');
    expect(date, LocalDate(2026, 2, 9));
    expect(date.toIso(), '2026-02-09');
  });

  test('неверные даты отвергаются', () {
    expect(() => LocalDate(2026, 2, 30), throwsArgumentError);
    expect(() => LocalDate.parse('2026-2-9'), throwsFormatException);
    expect(() => LocalDate.parse('мусор'), throwsFormatException);
  });

  test('addDays переходит через месяц и год', () {
    expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
    expect(LocalDate(2026, 3, 1).addDays(-1), LocalDate(2026, 2, 28));
    expect(LocalDate(2028, 2, 28).addDays(1), LocalDate(2028, 2, 29));
  });

  test('daysUntil и сравнение', () {
    final a = LocalDate(2026, 11, 14);
    final b = LocalDate(2026, 11, 20);
    expect(a.daysUntil(b), 6);
    expect(b.daysUntil(a), -6);
    expect(a < b, isTrue);
    expect(b >= a, isTrue);
    expect(a == LocalDate(2026, 11, 14), isTrue);
  });

  test('день недели: 1 — понедельник', () {
    expect(LocalDate(2026, 11, 16).weekday, 1);
    expect(LocalDate(2026, 11, 22).weekday, 7);
  });

  test('daysInMonth учитывает високосный год', () {
    expect(LocalDate.daysInMonth(2028, 2), 29);
    expect(LocalDate.daysInMonth(2026, 2), 28);
    expect(LocalDate.daysInMonth(2026, 12), 31);
  });
}
