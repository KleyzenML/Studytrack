import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:studytrack/core/notifications/notification_scheduler.dart';

/// Уведомления для Windows.
///
/// У плагина на Windows нет планировщика, поэтому время считает само
/// приложение: раз в [tickEvery] оно смотрит, не пора ли что-то показать, и
/// показывает обычное всплывающее уведомление Windows. Работает, пока
/// приложение запущено (окно может быть свёрнуто).
class WindowsNotificationScheduler implements NotificationScheduler {
  WindowsNotificationScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    this.tickEvery = const Duration(seconds: 20),
    DateTime Function()? clock,
    Future<void> Function(ScheduledNotice notice)? showNotice,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _clock = clock ?? DateTime.now,
        _showOverride = showNotice;

  final FlutterLocalNotificationsPlugin _plugin;
  final Duration tickEvery;
  final DateTime Function() _clock;
  final Future<void> Function(ScheduledNotice notice)? _showOverride;

  /// Уведомление, опоздавшее больше чем на это (компьютер спал), не
  /// показываем: оно уже не про «сейчас».
  static const Duration lateTolerance = Duration(hours: 1);

  /// Предел на случай очень большого списка.
  static const int _maxPending = 400;

  /// Постоянный идентификатор приложения для Windows. Не менять: по нему
  /// Windows узнаёт наши уведомления.
  static const String _appUserModelId = 'StudyTrack.App';
  static const String _guid = '7b1c3a52-4d0e-4f8a-9c21-5e6a8f0d3b94';

  List<ScheduledNotice> _pending = const [];
  Timer? _timer;

  @visibleForTesting
  List<ScheduledNotice> get pending => List.unmodifiable(_pending);

  @override
  Future<void> init({required void Function(String payload) onOpen}) async {
    if (_showOverride != null) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        windows: WindowsInitializationSettings(
          appName: 'StudyTrack',
          appUserModelId: _appUserModelId,
          guid: _guid,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onOpen(payload);
      },
    );
  }

  @override
  Future<String?> launchPayload() async => null;

  /// «Разрешено»: отдельного запроса разрешения на Windows нет.
  @override
  Future<NotificationStatus> status() async => NotificationStatus.unknown;

  @override
  Future<bool> requestNotifications() async => true;

  @override
  Future<void> requestExact() async {}

  @override
  Future<void> setChannelText({
    required String name,
    required String description,
  }) async {}

  @override
  Future<void> replaceAll(List<ScheduledNotice> notices) async {
    final now = _clock();
    final future = notices.where((n) => n.when.isAfter(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    _pending = future.take(_maxPending).toList();

    _timer?.cancel();
    _timer = null;
    if (_pending.isEmpty) return;
    _timer = Timer.periodic(tickEvery, (_) => unawaited(tick()));
  }

  /// Показывает всё, что пора показать. Вызывается таймером; открыт для
  /// проверки в тестах.
  @visibleForTesting
  Future<void> tick() async {
    final now = _clock();
    final due = _pending.where((n) => !n.when.isAfter(now)).toList();
    if (due.isEmpty) return;
    _pending = _pending.where((n) => n.when.isAfter(now)).toList();
    if (_pending.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
    for (final notice in due) {
      if (now.difference(notice.when) > lateTolerance) continue;
      try {
        await _show(notice);
      } catch (error) {
        // Одно неудавшееся уведомление не должно ломать остальные.
        debugPrint('Не удалось показать уведомление: ${error.runtimeType}');
      }
    }
  }

  Future<void> _show(ScheduledNotice notice) {
    final override = _showOverride;
    if (override != null) return override(notice);
    return _plugin.show(
      id: notice.id,
      title: notice.title,
      body: notice.body,
      notificationDetails: const NotificationDetails(
        windows: WindowsNotificationDetails(),
      ),
      payload: notice.payload,
    );
  }

  @override
  Future<void> showNow({required String title, required String body}) {
    return _plugin.show(
      id: 2147483000,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        windows: WindowsNotificationDetails(),
      ),
    );
  }

  /// Останавливает таймер (для тестов и выхода).
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
