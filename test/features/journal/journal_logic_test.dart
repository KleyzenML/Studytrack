import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_query.dart';

JournalEntry entry(
  String id, {
  String title = '',
  String body = '',
  JournalMode mode = JournalMode.free,
  LocalDate? date,
  int minutes = 600,
  List<JournalAnswer> answers = const [],
}) {
  final time = DateTime.utc(2026, 11, 10, 12);
  return JournalEntry(
    id: id,
    mode: mode,
    title: title,
    body: body,
    when: WallTime(date ?? LocalDate(2026, 11, 18), minutes),
    answers: answers,
    createdAt: time,
    updatedAt: time,
  );
}

void main() {
  group('JournalDraft', () {
    final when = WallTime(LocalDate(2026, 11, 18), 600);

    test('пустая свободная запись', () {
      expect(
        JournalDraft(mode: JournalMode.free, when: when, title: ' ', body: '\n')
            .isBlank,
        isTrue,
      );
      expect(
        JournalDraft(mode: JournalMode.free, when: when, body: 'x').isBlank,
        isFalse,
      );
    });

    test('структурная запись без ответов пуста', () {
      final draft = JournalDraft(
        mode: JournalMode.structured,
        when: when,
        answers: const [
          JournalAnswer(questionKey: 'feel'),
          JournalAnswer(questionKey: 'news', text: '  '),
        ],
      );
      expect(draft.isBlank, isTrue);
    });

    test('cleanAnswers: убирает пустые, повторы, чужие ключи и оценки вне 1..5', () {
      final draft = JournalDraft(
        mode: JournalMode.structured,
        when: when,
        answers: const [
          JournalAnswer(questionKey: 'feel', scale: 4, text: ' ок '),
          JournalAnswer(questionKey: 'feel', scale: 2),
          JournalAnswer(questionKey: 'energy', scale: 9, text: 'мало'),
          JournalAnswer(questionKey: 'unknown', text: 'x'),
          JournalAnswer(questionKey: 'news'),
        ],
      );
      final clean = draft.cleanAnswers;
      expect(clean.map((a) => a.questionKey), ['feel', 'energy']);
      expect(clean[0].scale, 4);
      expect(clean[0].text, 'ок');
      expect(clean[1].scale, isNull);
    });

    test('сравнение игнорирует пустые ответы', () {
      final a = JournalDraft(
        mode: JournalMode.structured,
        when: when,
        answers: const [JournalAnswer(questionKey: 'feel', scale: 3)],
      );
      final b = JournalDraft(
        mode: JournalMode.structured,
        when: when,
        answers: const [
          JournalAnswer(questionKey: 'feel', scale: 3),
          JournalAnswer(questionKey: 'news', text: ''),
        ],
      );
      expect(a == b, isTrue);
    });
  });

  group('запросы', () {
    test('сначала новые: по дню, потом по времени', () {
      final result = sortJournal([
        entry('a', date: LocalDate(2026, 11, 17), minutes: 900),
        entry('b', date: LocalDate(2026, 11, 18), minutes: 500),
        entry('c', date: LocalDate(2026, 11, 18), minutes: 700),
      ]);
      expect(result.map((e) => e.id), ['c', 'b', 'a']);
    });

    test('поиск без учёта регистра и ё, по всем словам', () {
      final entries = [
        entry('a', title: 'Ёлка', body: 'Купили ЕЛКУ'),
        entry('b', body: 'Прогулка в парке'),
        entry(
          'c',
          mode: JournalMode.structured,
          answers: const [JournalAnswer(questionKey: 'proud_of', text: 'Сдал экзамен')],
        ),
      ];
      expect(searchJournal(entries, 'елка').map((e) => e.id), ['a']);
      expect(searchJournal(entries, 'ПАРК').map((e) => e.id), ['b']);
      expect(searchJournal(entries, 'сдал экзамен').map((e) => e.id), ['c']);
      expect(searchJournal(entries, 'сдал парк'), isEmpty);
      expect(searchJournal(entries, '  ').length, 3);
    });

    test('записи по дням и итоги дня', () {
      final entries = [
        entry('a', date: LocalDate(2026, 11, 18)),
        entry('b', date: LocalDate(2026, 11, 18), mode: JournalMode.structured),
        entry('c', date: LocalDate(2026, 11, 19)),
      ];
      final byDay = entriesByDay(entries);
      expect(byDay[LocalDate(2026, 11, 18)]!.length, 2);
      expect(byDay.length, 2);
      expect(structuredEntryOn(entries, LocalDate(2026, 11, 18))!.id, 'b');
      expect(structuredEntryOn(entries, LocalDate(2026, 11, 19)), isNull);
    });

    test('сетка месяца: 42 дня, начинается с нужного дня недели', () {
      final grid = journalMonthGrid(2026, 11); // 1 ноября 2026 — воскресенье
      expect(grid.length, 42);
      expect(grid.first, LocalDate(2026, 10, 26)); // понедельник
      expect(grid.contains(LocalDate(2026, 11, 30)), isTrue);
      final sunday = journalMonthGrid(2026, 11, weekStart: 7);
      expect(sunday.first, LocalDate(2026, 11, 1));
    });

    test('сдвиг месяца через границу года', () {
      expect(shiftMonth(LocalDate(2026, 12, 15), 1), LocalDate(2027, 1, 1));
      expect(shiftMonth(LocalDate(2026, 1, 31), -1), LocalDate(2025, 12, 1));
    });
  });
}
