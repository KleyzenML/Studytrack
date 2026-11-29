import 'package:studytrack/core/database/notification_ids.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/shared/models/recurrence.dart';

/// Сколько ближайших срабатываний держим запланированными. Телефон сам
/// ничего не пересчитывает, пока приложение закрыто, поэтому запас должен
/// покрывать несколько недель без запуска. Не больше kNotificationsPerReminder.
int lookAheadCount(Recurrence? rule) {
  if (rule == null) return 1;
  return switch (rule.type) {
    RecurrenceType.daily => 30,
    RecurrenceType.weekdays => 30,
    RecurrenceType.weekly => 12,
    RecurrenceType.monthly => 12,
  };
}

/// Ближайшие срабатывания, строго позже [now], не больше [count].
///
/// Правило повтора применяется к дате первого срабатывания. Ряд идёт
/// по датам: для «каждого месяца» запоминается исходное число, чтобы 31-е
/// после февраля снова стало 31-м.
List<WallTime> upcomingOccurrences(
  WallTime first,
  Recurrence? rule,
  DateTime now, {
  required int count,
}) {
  if (count <= 0) return const [];
  final result = <WallTime>[];

  bool isFuture(WallTime time) => time.toDateTime().isAfter(now);

  if (rule == null || !rule.isValid) {
    return isFuture(first) ? [first] : const [];
  }

  final anchored = rule.type == RecurrenceType.monthly && rule.dayOfMonth == null
      ? rule.withDayOfMonth(first.date.day)
      : rule;

  var current = first.date;
  // Предохранитель: не больше ~12 лет шагов по дням.
  for (var step = 0; step < 4500 && result.length < count; step++) {
    final candidate = first.withDate(current);
    if (isFuture(candidate)) result.add(candidate);

    final next = nextOccurrence(anchored, current, current);
    if (next == null) break;
    current = next;
  }
  return result;
}

/// Все уведомления, которые должны быть запланированы сейчас.
List<ScheduledNotice> buildNotices(
  Iterable<Reminder> reminders,
  DateTime now,
) {
  final notices = <ScheduledNotice>[];
  for (final reminder in reminders) {
    if (!reminder.isLive) continue;

    final times = upcomingOccurrences(
      reminder.remindAt,
      reminder.repeat,
      now,
      count: lookAheadCount(reminder.repeat),
    );
    final payload = reminder.isLinked
        ? 'task:${reminder.taskId}'
        : 'reminder:${reminder.id}';

    for (var k = 0; k < times.length && k < kNotificationsPerReminder; k++) {
      notices.add(
        ScheduledNotice(
          id: reminder.notificationId * kNotificationsPerReminder + k,
          title: reminder.title,
          when: times[k].toDateTime(),
          payload: payload,
        ),
      );
    }
  }
  return notices;
}

/// Следующее срабатывание живого напоминания (для подписи в списке).
WallTime? nextFire(Reminder reminder, DateTime now) {
  if (!reminder.isLive) return null;
  final list = upcomingOccurrences(
    reminder.remindAt,
    reminder.repeat,
    now,
    count: 1,
  );
  return list.isEmpty ? null : list.first;
}

/// Нужна, чтобы тесты и экран использовали один способ получить сегодня.
LocalDate dateOf(DateTime moment) => LocalDate.fromDateTime(moment);
