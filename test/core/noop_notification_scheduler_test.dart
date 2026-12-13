import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/notifications/noop_notification_scheduler.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';

void main() {
  const scheduler = NoopNotificationScheduler();

  test('веб-планировщик ничего не делает и не падает', () async {
    await scheduler.init(onOpen: (_) {});
    await scheduler.replaceAll([
      ScheduledNotice(
        id: 1,
        title: 'Тест',
        when: DateTime(2030),
        payload: 'task:1',
      ),
    ]);
    await scheduler.showNow(title: 'a', body: 'b');
    await scheduler.setChannelText(name: 'n', description: 'd');
    expect(await scheduler.launchPayload(), isNull);
    expect(await scheduler.requestNotifications(), isFalse);
  });

  test('экраны не просят разрешений, которых в вебе нет', () async {
    final status = await scheduler.status();
    expect(status.notificationsAllowed, isTrue);
    expect(status.exactAllowed, isTrue);
  });
}
