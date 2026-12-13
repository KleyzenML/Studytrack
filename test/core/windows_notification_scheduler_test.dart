import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/core/notifications/windows_notification_scheduler.dart';

void main() {
  late DateTime now;
  late List<int> shown;
  late WindowsNotificationScheduler scheduler;

  ScheduledNotice notice(int id, Duration after) => ScheduledNotice(
        id: id,
        title: 't$id',
        when: now.add(after),
        payload: 'reminder:$id',
      );

  setUp(() {
    now = DateTime(2026, 12, 14, 10);
    shown = [];
    scheduler = WindowsNotificationScheduler(
      clock: () => now,
      showNotice: (n) async => shown.add(n.id),
    );
  });

  tearDown(() => scheduler.dispose());

  test('показывает уведомление, когда его время пришло', () async {
    await scheduler.replaceAll([notice(1, const Duration(minutes: 5))]);

    await scheduler.tick();
    expect(shown, isEmpty);

    now = now.add(const Duration(minutes: 5));
    await scheduler.tick();
    expect(shown, [1]);
  });

  test('одно уведомление не показывается дважды', () async {
    await scheduler.replaceAll([notice(1, const Duration(minutes: 1))]);
    now = now.add(const Duration(minutes: 2));

    await scheduler.tick();
    await scheduler.tick();
    expect(shown, [1]);
  });

  test('прошедшие уведомления при замене списка отбрасываются', () async {
    await scheduler.replaceAll([
      notice(1, const Duration(minutes: -5)),
      notice(2, const Duration(minutes: 5)),
    ]);
    expect(scheduler.pending.map((n) => n.id), [2]);
  });

  test('замена списка отменяет старый', () async {
    await scheduler.replaceAll([notice(1, const Duration(minutes: 5))]);
    await scheduler.replaceAll([notice(2, const Duration(minutes: 5))]);

    now = now.add(const Duration(minutes: 6));
    await scheduler.tick();
    expect(shown, [2]);
  });

  test('сильно опоздавшее уведомление (компьютер спал) пропускается', () async {
    await scheduler.replaceAll([notice(1, const Duration(minutes: 5))]);
    now = now.add(const Duration(hours: 3));

    await scheduler.tick();
    expect(shown, isEmpty);
    expect(scheduler.pending, isEmpty);
  });

  test('порядок показа — по времени', () async {
    await scheduler.replaceAll([
      notice(2, const Duration(minutes: 10)),
      notice(1, const Duration(minutes: 5)),
    ]);
    now = now.add(const Duration(minutes: 11));
    await scheduler.tick();
    expect(shown, [1, 2]);
  });
}
