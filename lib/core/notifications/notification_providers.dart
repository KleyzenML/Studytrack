import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/notifications/local_notification_scheduler.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/core/notifications/notification_taps.dart';

/// Планировщик уведомлений. В main подменяется уже инициализированным,
/// в тестах — подделкой.
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return LocalNotificationScheduler();
});

final notificationTapsProvider = Provider<NotificationTaps>((ref) {
  return NotificationTaps();
});

/// Разрешения на уведомления и точные будильники. Обновляется через
/// `ref.invalidate`, когда пользователь вернулся из настроек телефона.
final notificationStatusProvider = FutureProvider<NotificationStatus>((ref) {
  return ref.watch(notificationSchedulerProvider).status();
});
