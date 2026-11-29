import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:studytrack/core/notifications/notice_source.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminder_schedule.dart';
import 'package:studytrack/features/reminders/domain/reminders_repository.dart';

/// Держит уведомления телефона в соответствии с базой данных.
/// База — источник правды, уведомления — производное состояние: при любом
/// изменении (и при возврате в приложение) они пересоздаются целиком.
class ReminderSync {
  ReminderSync({
    required RemindersRepository repository,
    required NotificationScheduler scheduler,
    List<NoticeSource> extraSources = const [],
    DateTime Function()? clock,
  })  : _repository = repository, // ignore: prefer_initializing_formals
        _scheduler = scheduler, // ignore: prefer_initializing_formals
        _extraSources = extraSources, // ignore: prefer_initializing_formals
        _clock = clock ?? DateTime.now;

  final RemindersRepository _repository;
  final NotificationScheduler _scheduler;
  final List<NoticeSource> _extraSources;
  final DateTime Function() _clock;

  StreamSubscription<List<Reminder>>? _subscription;
  final _extraSubscriptions = <StreamSubscription<List<ScheduledNotice>>>[];
  List<Reminder> _latest = const [];

  /// Последние уведомления каждого дополнительного источника.
  late final List<List<ScheduledNotice>> _extra =
      List.generate(_extraSources.length, (_) => const <ScheduledNotice>[]);

  /// Очередь: пересоздания идут строго по одному, без наложения.
  Future<void> _queue = Future<void>.value();

  /// Сколько раз пересоздавали (для тестов).
  int runs = 0;

  void start() {
    _subscription ??= _repository.watchReminders().listen(
      (reminders) {
        _latest = reminders;
        unawaited(resync());
      },
      onError: (Object error) {
        debugPrint('Ошибка чтения напоминаний: ${error.runtimeType}');
      },
    );
    if (_extraSubscriptions.isEmpty) {
      for (var i = 0; i < _extraSources.length; i++) {
        _extraSubscriptions.add(
          _extraSources[i].watchNotices().listen(
            (notices) {
              _extra[i] = notices;
              unawaited(resync());
            },
            onError: (Object error) {
              debugPrint('Ошибка источника уведомлений: ${error.runtimeType}');
            },
          ),
        );
      }
    }
  }

  /// Пересоздаёт уведомления по последним известным данным.
  Future<void> resync() {
    _queue = _queue.then((_) async {
      try {
        runs++;
        final now = _clock();
        await _scheduler.replaceAll([
          ...buildNotices(_latest, now),
          // Уведомления других модулей; прошедшие отбрасываем.
          for (final list in _extra)
            for (final notice in list)
              if (notice.when.isAfter(now)) notice,
        ]);
      } catch (error) {
        // Уведомления вторичны: сбой не должен ронять приложение.
        debugPrint('Не удалось обновить уведомления: ${error.runtimeType}');
      }
    });
    return _queue;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    for (final subscription in _extraSubscriptions) {
      await subscription.cancel();
    }
    _extraSubscriptions.clear();
  }
}
