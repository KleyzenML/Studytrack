import 'package:studytrack/core/notifications/notification_scheduler.dart';

/// Подделка планировщика: ничего не показывает, но запоминает вызовы.
class FakeNotificationScheduler implements NotificationScheduler {
  FakeNotificationScheduler({
    this.notificationsAllowed = true,
    this.exactAllowed = true,
  });

  bool notificationsAllowed;
  bool exactAllowed;

  List<ScheduledNotice> scheduled = const [];
  int replaceCalls = 0;
  int permissionRequests = 0;
  int exactRequests = 0;
  final shownNow = <String>[];
  final channelTexts = <(String, String)>[];

  @override
  Future<void> init({required void Function(String payload) onOpen}) async {}

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<NotificationStatus> status() async => NotificationStatus(
        notificationsAllowed: notificationsAllowed,
        exactAllowed: exactAllowed,
      );

  @override
  Future<bool> requestNotifications() async {
    permissionRequests++;
    notificationsAllowed = true;
    return true;
  }

  @override
  Future<void> requestExact() async {
    exactRequests++;
    exactAllowed = true;
  }

  @override
  Future<void> replaceAll(List<ScheduledNotice> notices) async {
    replaceCalls++;
    scheduled = notices;
  }

  @override
  Future<void> setChannelText({
    required String name,
    required String description,
  }) async {
    channelTexts.add((name, description));
  }

  @override
  Future<void> showNow({required String title, required String body}) async {
    shownNow.add(title);
  }
}
