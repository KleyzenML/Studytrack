import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/notifications/notification_providers.dart';

/// Просит разрешение на уведомления в тот момент, когда оно нужно:
/// пользователь только что создал напоминание. Сбой запроса не страшен —
/// напоминание уже сохранено, а экран «Напоминания» покажет, чего не хватает.
Future<void> askNotificationPermissionIfNeeded(WidgetRef ref) async {
  try {
    final scheduler = ref.read(notificationSchedulerProvider);
    final status = await scheduler.status();
    if (!status.notificationsAllowed) {
      await scheduler.requestNotifications();
    }
    ref.invalidate(notificationStatusProvider);
  } catch (_) {
    // Намеренно молчим: см. описание функции.
  }
}
