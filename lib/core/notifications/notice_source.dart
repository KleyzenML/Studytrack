import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/notifications/notification_scheduler.dart';

/// Источник уведомлений от модуля (например, «Письмо себе»). Модули не
/// импортируют друг друга, поэтому уведомления собираются через этот интерфейс.
abstract class NoticeSource {
  /// Текущий список будущих уведомлений; обновляется при каждом изменении данных.
  Stream<List<ScheduledNotice>> watchNotices();
}

/// Подключённые источники. По умолчанию пусто; в main подставляется список.
final noticeSourcesProvider = Provider<List<NoticeSource>>((ref) => const []);
