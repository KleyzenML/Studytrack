import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/recurrence.dart';

void main() {
  final today = LocalDate(2026, 11, 18); // среда

  group('nextOccurrence', () {
    test('каждый день: следующий день после срока', () {
      const rule = Recurrence(type: RecurrenceType.daily);
      expect(nextOccurrence(rule, LocalDate(2026, 11, 20), today),
          LocalDate(2026, 11, 21));
    });

    test('просроченная ежедневная не создаёт копии в прошлом', () {
      const rule = Recurrence(type: RecurrenceType.daily);
      expect(nextOccurrence(rule, LocalDate(2026, 11, 1), today),
          LocalDate(2026, 11, 19));
    });

    test('раз в неделю сохраняет день недели', () {
      const rule = Recurrence(type: RecurrenceType.weekly);
      // срок вторник 10-го, сегодня среда 18-го → вторник 24-го
      expect(nextOccurrence(rule, LocalDate(2026, 11, 10), today),
          LocalDate(2026, 11, 24));
      // срок в будущем → ровно через неделю
      expect(nextOccurrence(rule, LocalDate(2026, 11, 20), today),
          LocalDate(2026, 11, 27));
    });

    test('раз в месяц: 31-е уходит в последний день короткого месяца', () {
      const rule = Recurrence(type: RecurrenceType.monthly, dayOfMonth: 31);
      final feb = nextOccurrence(rule, LocalDate(2027, 1, 31), LocalDate(2027, 1, 31));
      expect(feb, LocalDate(2027, 2, 28));
      final mar = nextOccurrence(rule, feb!, feb);
      expect(mar, LocalDate(2027, 3, 31)); // число не «съелось»
    });

    test('по дням недели: ближайший выбранный день', () {
      const rule = Recurrence(
        type: RecurrenceType.weekdays,
        weekdays: {1, 5}, // пн, пт
      );
      expect(nextOccurrence(rule, today, today), LocalDate(2026, 11, 20));
      expect(nextOccurrence(rule, LocalDate(2026, 11, 20), today),
          LocalDate(2026, 11, 23));
    });

    test('неполное правило даёт null', () {
      const rule = Recurrence(type: RecurrenceType.weekdays);
      expect(rule.isValid, isFalse);
      expect(nextOccurrence(rule, today, today), isNull);
    });
  });

  group('JSON', () {
    test('круг: запись и чтение', () {
      const rule = Recurrence(
        type: RecurrenceType.weekdays,
        weekdays: {3, 1},
        spawnedId: 'abc',
      );
      expect(Recurrence.tryParse(rule.toJson()), rule);
    });

    test('мусор не роняет приложение', () {
      expect(Recurrence.tryParse(null), isNull);
      expect(Recurrence.tryParse(''), isNull);
      expect(Recurrence.tryParse('{плохо'), isNull);
      expect(Recurrence.tryParse('[1,2]'), isNull);
      expect(Recurrence.tryParse('{"type":"никогда"}'), isNull);
    });

    test('лишние значения отбрасываются', () {
      final rule = Recurrence.tryParse(
        '{"type":"weekdays","weekdays":[0,2,9,"x"],"dayOfMonth":99}',
      );
      expect(rule!.weekdays, {2});
      expect(rule.dayOfMonth, isNull);
    });
  });
}
