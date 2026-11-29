import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:studytrack/core/notifications/notification_scheduler.dart';

/// Реализация на flutter_local_notifications (только Android).
///
/// Время передаётся плагину как абсолютный момент (UTC): мы сами считаем его
/// из «стенового» времени по текущему поясу устройства, поэтому
/// определять название пояса не нужно.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'reminders';

  /// Верхний предел, чтобы не упереться в лимит будильников Android (500).
  static const _maxPending = 400;

  /// Префиксы наших уведомлений: чужие (будущие модули) не трогаем.
  static const _ownPrefixes = ['task:', 'reminder:', 'letter:'];

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  NotificationDetails _details(String channelName, String channelDescription) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
  }

  // Текст канала виден в системных настройках уведомлений телефона; язык
  // подставляет setChannelText. До первого вызова — нейтральные слова.
  String _channelName = 'Reminders';
  String _channelDescription = 'StudyTrack';

  NotificationDetails get _defaultDetails =>
      _details(_channelName, _channelDescription);

  @override
  Future<void> setChannelText({
    required String name,
    required String description,
  }) async {
    _channelName = name;
    _channelDescription = description;
    // Повторное создание канала с тем же id меняет только его название и
    // описание; настройки пользователя (звук и т. п.) сохраняются.
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        _channelId,
        name,
        description: description,
        importance: Importance.max,
      ),
    );
  }

  @override
  Future<void> init({required void Function(String payload) onOpen}) async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onOpen(payload);
      },
    );
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<NotificationStatus> status() async {
    final android = _android;
    if (android == null) return NotificationStatus.unknown;
    final enabled = await android.areNotificationsEnabled() ?? true;
    final exact = await android.canScheduleExactNotifications() ?? true;
    return NotificationStatus(
      notificationsAllowed: enabled,
      exactAllowed: exact,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    return await _android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> requestExact() async {
    await _android?.requestExactAlarmsPermission();
  }

  bool _isOurs(String? payload) {
    if (payload == null) return false;
    return _ownPrefixes.any(payload.startsWith);
  }

  @override
  Future<void> replaceAll(List<ScheduledNotice> notices) async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (_isOurs(request.payload)) {
        await _plugin.cancel(id: request.id);
      }
    }

    final status = await this.status();
    final mode = status.exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    final future = notices.where((n) => n.when.isAfter(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));

    for (final notice in future.take(_maxPending)) {
      try {
        await _plugin.zonedSchedule(
          id: notice.id,
          title: notice.title,
          body: notice.body,
          scheduledDate: tz.TZDateTime.from(notice.when, tz.UTC),
          notificationDetails: _defaultDetails,
          androidScheduleMode: mode,
          payload: notice.payload,
        );
      } catch (error) {
        // Одно неудавшееся уведомление не должно ломать остальные.
        debugPrint('Не удалось запланировать уведомление: ${error.runtimeType}');
      }
    }
  }

  @override
  Future<void> showNow({required String title, required String body}) {
    return _plugin.show(
      id: 2147483000,
      title: title,
      body: body,
      notificationDetails: _defaultDetails,
    );
  }
}
