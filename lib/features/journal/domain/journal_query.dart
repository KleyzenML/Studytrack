import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/text_utils.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';

/// Сначала новые: по дате записи, внутри дня — по времени.
int compareJournalNewestFirst(JournalEntry a, JournalEntry b) {
  final byWhen = b.when.compareTo(a.when);
  if (byWhen != 0) return byWhen;
  return b.createdAt.compareTo(a.createdAt);
}

List<JournalEntry> sortJournal(Iterable<JournalEntry> entries) {
  return [...entries]..sort(compareJournalNewestFirst);
}

/// Весь текст записи одной строкой для поиска (без учёта регистра и «ё»).
String journalSearchText(JournalEntry entry) {
  final parts = <String>[entry.title, entry.body];
  for (final answer in entry.answers) {
    final text = answer.text;
    if (text != null) parts.add(text);
  }
  return foldText(parts.join('\n'));
}

/// Записи, в которых есть все слова запроса. Пустой запрос — все записи.
List<JournalEntry> searchJournal(Iterable<JournalEntry> entries, String query) {
  final words = foldText(query)
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  final sorted = sortJournal(entries);
  if (words.isEmpty) return sorted;
  return [
    for (final entry in sorted)
      if (words.every(journalSearchText(entry).contains)) entry,
  ];
}

/// Записи по дням — для календаря.
Map<LocalDate, List<JournalEntry>> entriesByDay(Iterable<JournalEntry> entries) {
  final result = <LocalDate, List<JournalEntry>>{};
  for (final entry in sortJournal(entries)) {
    result.putIfAbsent(entry.date, () => <JournalEntry>[]).add(entry);
  }
  return result;
}

/// Структурированная запись этого дня (если есть).
JournalEntry? structuredEntryOn(Iterable<JournalEntry> entries, LocalDate day) {
  for (final entry in entries) {
    if (entry.isStructured && entry.date == day) return entry;
  }
  return null;
}

/// Сетка месяца: 6 недель по 7 дней. [weekStart]: 1 — понедельник … 7 — воскресенье.
List<LocalDate> journalMonthGrid(int year, int month, {int weekStart = 1}) {
  final first = LocalDate(year, month, 1);
  final offset = (first.weekday - weekStart + 7) % 7;
  final start = first.addDays(-offset);
  return [for (var i = 0; i < 42; i++) start.addDays(i)];
}

/// Первое число месяца со сдвигом на [delta] месяцев.
LocalDate shiftMonth(LocalDate date, int delta) {
  final total = date.year * 12 + (date.month - 1) + delta;
  return LocalDate(total ~/ 12, total % 12 + 1, 1);
}
