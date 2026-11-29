import 'package:studytrack/core/utils/local_date.dart';

/// Быстрый выбор срока открытия письма.
enum LetterPreset { week, month, threeMonths, year }

/// Дата открытия для [preset], считая от [today]. Если в новом месяце нет
/// такого числа (31-е), берётся последний день месяца.
LocalDate presetDate(LocalDate today, LetterPreset preset) {
  return switch (preset) {
    LetterPreset.week => today.addDays(7),
    LetterPreset.month => addMonthsClamped(today, 1),
    LetterPreset.threeMonths => addMonthsClamped(today, 3),
    LetterPreset.year => addMonthsClamped(today, 12),
  };
}

LocalDate addMonthsClamped(LocalDate date, int delta) {
  final total = date.year * 12 + (date.month - 1) + delta;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final last = LocalDate.daysInMonth(year, month);
  return LocalDate(year, month, date.day > last ? last : date.day);
}
