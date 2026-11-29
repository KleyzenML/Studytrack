import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/features/reminders/application/reminder_sync.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';

// ignore: always_use_package_imports
import '../../helpers/fake_notification_scheduler.dart';
// ignore: always_use_package_imports
import '../../helpers/fake_reminders_repository.dart';

void main() {
  final now = DateTime(2026, 11, 18, 10);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('при запуске планирует то, что в базе', () async {
    final repo = FakeRemindersRepository(
      reminders: [
        Reminder(
          id: 'a',
          title: 'Позвонить',
          remindAt: wall(2026, 11, 19, 9),
          repeat: null,
          isEnabled: true,
          notificationId: 1,
        ),
      ],
    );
    final scheduler = FakeNotificationScheduler();
    final sync = ReminderSync(repository: repo, scheduler: scheduler, clock: () => now)
      ..start();
    await settle();
    await sync.resync();

    expect(scheduler.scheduled.map((n) => n.title), ['Позвонить']);
    await sync.dispose();
  });

  test('выключение снимает уведомление, включение возвращает', () async {
    final repo = FakeRemindersRepository(
      reminders: [
        Reminder(
          id: 'a',
          title: 'X',
          remindAt: wall(2026, 11, 19, 9),
          repeat: null,
          isEnabled: true,
          notificationId: 1,
        ),
      ],
    );
    final scheduler = FakeNotificationScheduler();
    final sync = ReminderSync(repository: repo, scheduler: scheduler, clock: () => now)
      ..start();
    await settle();

    await repo.setEnabled('a', enabled: false);
    await settle();
    await sync.resync();
    expect(scheduler.scheduled, isEmpty);

    await repo.setEnabled('a', enabled: true);
    await settle();
    await sync.resync();
    expect(scheduler.scheduled, hasLength(1));
    await sync.dispose();
  });

  test('сбой планировщика не роняет синхронизацию', () async {
    final repo = FakeRemindersRepository();
    final scheduler = _ThrowingScheduler();
    final sync = ReminderSync(repository: repo, scheduler: scheduler, clock: () => now)
      ..start();
    await settle();

    await expectLater(sync.resync(), completes);
    await sync.dispose();
  });
}

class _ThrowingScheduler extends FakeNotificationScheduler {
  @override
  Future<void> replaceAll(List<dynamic> notices) async {
    throw StateError('сбой');
  }
}
