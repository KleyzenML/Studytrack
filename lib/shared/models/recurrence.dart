import 'dart:convert';
import 'dart:math' as math;

import 'package:studytrack/core/utils/local_date.dart';

enum RecurrenceType {
  /// Каждый день.
  daily,

  /// Каждую неделю в тот же день недели, что и срок задачи.
  weekly,

  /// Каждый месяц в то же число (в коротких месяцах — в последний день).
  monthly,

  /// По выбранным дням недели (1 — понедельник … 7 — воскресенье).
  weekdays,
}

/// Правило повторения задачи. Модель простая и предсказуемая: следующая
/// задача создаётся в момент, когда вы отмечаете текущую выполненной.
class Recurrence {
  const Recurrence({
    required this.type,
    this.weekdays = const {},
    this.dayOfMonth,
    this.spawnedId,
  });

  final RecurrenceType type;

  /// Только для [RecurrenceType.weekdays].
  final Set<int> weekdays;

  /// Только для [RecurrenceType.monthly]. Запоминает исходное число, чтобы
  /// «31-е» не превращалось в «28-е» навсегда после февраля.
  final int? dayOfMonth;

  /// Идентификатор задачи, созданной при выполнении этой. Нужен, чтобы при
  /// отмене выполнения убрать лишнюю следующую задачу.
  final String? spawnedId;

  /// Достаточно ли данных для работы правила.
  bool get isValid => type != RecurrenceType.weekdays || weekdays.isNotEmpty;

  Recurrence withDayOfMonth(int? value) => Recurrence(
        type: type,
        weekdays: weekdays,
        dayOfMonth: value,
        spawnedId: spawnedId,
      );

  Recurrence withSpawned(String? id) => Recurrence(
        type: type,
        weekdays: weekdays,
        dayOfMonth: dayOfMonth,
        spawnedId: id,
      );

  String toJson() {
    final sorted = weekdays.toList()..sort();
    return jsonEncode({
      'type': type.name,
      if (sorted.isNotEmpty) 'weekdays': sorted,
      if (dayOfMonth != null) 'dayOfMonth': dayOfMonth,
      if (spawnedId != null) 'spawned': spawnedId,
    });
  }

  /// Читает правило из базы. Пусто или повреждено — null (задача просто
  /// не повторяется, приложение не падает).
  static Recurrence? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return null;
      final type = RecurrenceType.values.asNameMap()[data['type']];
      if (type == null) return null;

      final rawDays = data['weekdays'];
      final days = <int>{
        if (rawDays is List)
          for (final day in rawDays)
            if (day is int && day >= 1 && day <= 7) day,
      };
      final dom = data['dayOfMonth'];
      final spawned = data['spawned'];
      return Recurrence(
        type: type,
        weekdays: days,
        dayOfMonth: dom is int && dom >= 1 && dom <= 31 ? dom : null,
        spawnedId: spawned is String ? spawned : null,
      );
    } on FormatException {
      return null;
    }
  }

  @override
  bool operator ==(Object other) {
    if (other is! Recurrence) return false;
    if (other.type != type ||
        other.dayOfMonth != dayOfMonth ||
        other.spawnedId != spawnedId ||
        other.weekdays.length != weekdays.length) {
      return false;
    }
    return other.weekdays.containsAll(weekdays);
  }

  @override
  int get hashCode {
    final sorted = weekdays.toList()..sort();
    return Object.hash(type, dayOfMonth, spawnedId, Object.hashAll(sorted));
  }
}

/// Дата следующей задачи: первое подходящее число СТРОГО после более
/// поздней из дат «срок задачи» и «сегодня». Так задача, выполненная с
/// опозданием, не создаёт кучу просроченных копий в прошлом.
/// null — если правило неполное.
LocalDate? nextOccurrence(
  Recurrence rule,
  LocalDate due,
  LocalDate today,
) {
  if (!rule.isValid) return null;
  final base = due >= today ? due : today;

  switch (rule.type) {
    case RecurrenceType.daily:
      return base.addDays(1);

    case RecurrenceType.weekly:
      final diff = due.daysUntil(base);
      final weeks = diff <= 0 ? 1 : diff ~/ 7 + 1;
      return due.addDays(7 * weeks);

    case RecurrenceType.monthly:
      final wanted = rule.dayOfMonth ?? due.day;
      var year = due.year;
      var month = due.month;
      // Цикл с запасом: за 1200 месяцев (100 лет) дата всегда найдётся.
      for (var i = 0; i < 1200; i++) {
        month++;
        if (month > 12) {
          month = 1;
          year++;
        }
        final day = math.min(wanted, LocalDate.daysInMonth(year, month));
        final candidate = LocalDate(year, month, day);
        if (candidate > base) return candidate;
      }
      return null;

    case RecurrenceType.weekdays:
      for (var i = 1; i <= 7; i++) {
        final candidate = base.addDays(i);
        if (rule.weekdays.contains(candidate.weekday)) return candidate;
      }
      return null;
  }
}
