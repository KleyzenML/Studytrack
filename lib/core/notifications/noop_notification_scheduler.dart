import 'package:studytrack/core/notifications/notification_scheduler.dart';

/// Уведомления для веб-версии: их там нет. Браузер не умеет показывать
/// запланированное уведомление, пока страница закрыта, без сервера, а
/// приложение работает без сети. Напоминания видны внутри приложения.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> init({required void Function(String payload) onOpen}) async {}

  @override
  Future<String?> launchPayload() async => null;

  /// «Разрешено», чтобы экраны не просили разрешение, которого не бывает.
  @override
  Future<NotificationStatus> status() async => NotificationStatus.unknown;

  @override
  Future<bool> requestNotifications() async => false;

  @override
  Future<void> requestExact() async {}

  @override
  Future<void> replaceAll(List<ScheduledNotice> notices) async {}

  @override
  Future<void> setChannelText({
    required String name,
    required String description,
  }) async {}

  @override
  Future<void> showNow({required String title, required String body}) async {}
}
