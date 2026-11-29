import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/notification_ids.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminder_schedule.dart';
import 'package:studytrack/shared/models/recurrence.dart';

WallTime w(String iso) => WallTime.parse(iso);

Reminder make(
  String id,
  String at, {
  Recurrence? repeat,
  bool enabled = true,
  bool taskActive = true,
  String? taskId,
  int nid = 1,
}) {
  return Reminder(
    id: id,
    title: 'T-$id',
    remindAt: w(at),
    repeat: repeat,
    isEnabled: enabled,
    notificationId: nid,
    taskId: taskId,
    taskActive: taskActive,
  );
}

void main() {
  final now = DateTime(2026, 11, 18, 10); // среда, 10:00

  group('upcomingOccurrences', () {
    test('одноразовое в будущем — одно срабатывание', () {
      final list = upcomingOccurrences(w('2026-11-18T18:00'), null, now, count: 5);
      expect(list.map((t) => t.toIso()), ['2026-11-18T18:00']);
    });

    test('одноразовое в прошлом — ничего', () {
      expect(upcomingOccurrences(w('2026-11-18T09:59'), null, now, count: 5), isEmpty);
      // ровно «сейчас» — уже не будущее
      expect(upcomingOccurrences(w('2026-11-18T10:00'), null, now, count: 5), isEmpty);
    });

    test('ежедневное, начатое давно: сегодняшнее время ещё впереди', () {
      const rule = Recurrence(type: RecurrenceType.daily);
      final list = upcomingOccurrences(w('2026-10-01T20:00'), rule, now, count: 3);
      expect(
        list.map((t) => t.toIso()),
        ['2026-11-18T20:00', '2026-11-19T20:00', '2026-11-20T20:00'],
      );
    });

    test('ежедневное, сегодняшнее время уже прошло — начинаем с завтра', () {
      const rule = Recurrence(type: RecurrenceType.daily);
      final list = upcomingOccurrences(w('2026-10-01T08:00'), rule, now, count: 2);
      expect(list.map((t) => t.toIso()), ['2026-11-19T08:00', '2026-11-20T08:00']);
    });

    test('еженедельное сохраняет день недели', () {
      const rule = Recurrence(type: RecurrenceType.weekly);
      final list = upcomingOccurrences(w('2026-11-02T09:00'), rule, now, count: 2);
      // 2 ноября — понедельник
      expect(list.map((t) => t.toIso()), ['2026-11-23T09:00', '2026-11-30T09:00']);
    });

    test('по дням недели', () {
      const rule = Recurrence(type: RecurrenceType.weekdays, weekdays: {1, 5});
      final list = upcomingOccurrences(w('2026-11-16T09:00'), rule, now, count: 3);
      // пн 16 прошло; пт 20, пн 23, пт 27 — но ряд идёт от якоря: 16 → 20 → 23 → 27
      expect(
        list.map((t) => t.toIso()),
        ['2026-11-20T09:00', '2026-11-23T09:00', '2026-11-27T09:00'],
      );
    });

    test('ежемесячное 31-го не «съедает» число после февраля', () {
      const rule = Recurrence(type: RecurrenceType.monthly);
      final list = upcomingOccurrences(
        w('2026-12-31T09:00'),
        rule,
        DateTime(2026, 12, 31, 12),
        count: 4,
      );
      expect(
        list.map((t) => t.toIso()),
        ['2027-01-31T09:00', '2027-02-28T09:00', '2027-03-31T09:00', '2027-04-30T09:00'],
      );
    });

    test('неполное правило ведёт себя как одноразовое', () {
      const rule = Recurrence(type: RecurrenceType.weekdays);
      final list = upcomingOccurrences(w('2026-11-19T09:00'), rule, now, count: 5);
      expect(list.map((t) => t.toIso()), ['2026-11-19T09:00']);
    });

    test('count = 0 — пусто', () {
      expect(upcomingOccurrences(w('2026-11-19T09:00'), null, now, count: 0), isEmpty);
    });
  });

  group('buildNotices', () {
    test('выключенные и закрытые не планируются', () {
      final notices = buildNotices(
        [
          make('on', '2026-11-19T09:00'),
          make('off', '2026-11-19T09:00', enabled: false, nid: 2),
          make('closed', '2026-11-19T09:00', taskId: 't', taskActive: false, nid: 3),
        ],
        now,
      );
      expect(notices, hasLength(1));
      expect(notices.single.title, 'T-on');
    });

    test('номера уникальны: id * 32 + k', () {
      const rule = Recurrence(type: RecurrenceType.daily);
      final notices = buildNotices(
        [
          make('a', '2026-11-19T09:00', repeat: rule, nid: 1),
          make('b', '2026-11-19T09:00', repeat: rule, nid: 2),
        ],
        now,
      );
      final ids = notices.map((n) => n.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.first, 1 * kNotificationsPerReminder);
      expect(ids, contains(2 * kNotificationsPerReminder + 13));
      expect(notices.where((n) => n.id < 2 * kNotificationsPerReminder), hasLength(30));
    });

    test('содержимое для открытия: задача и напоминание', () {
      final notices = buildNotices(
        [
          make('r', '2026-11-19T09:00', nid: 1),
          make('x', '2026-11-19T10:00', taskId: 'task-9', nid: 2),
        ],
        now,
      );
      expect(notices.map((n) => n.payload), ['reminder:r', 'task:task-9']);
    });

    test('время уведомления — по часам устройства', () {
      final notices = buildNotices([make('r', '2026-11-19T09:30')], now);
      expect(notices.single.when, DateTime(2026, 11, 19, 9, 30));
    });
  });

  test('nextFire: null у выключенного, ближайшее у включённого', () {
    expect(nextFire(make('a', '2026-11-19T09:00', enabled: false), now), isNull);
    expect(nextFire(make('a', '2026-11-19T09:00'), now)!.toIso(), '2026-11-19T09:00');
    expect(nextFire(make('a', '2026-11-01T09:00'), now), isNull);
  });
}
