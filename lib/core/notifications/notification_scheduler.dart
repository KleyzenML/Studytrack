/// Одно будущее уведомление. Источник правды — база данных; такие объекты
/// каждый раз пересчитываются из неё.
class ScheduledNotice {
  const ScheduledNotice({
    required this.id,
    required this.title,
    required this.when,
    required this.payload,
    this.body,
  });

  /// Номер уведомления в Android (уникальный).
  final int id;
  final String title;
  final String? body;

  /// Когда показать, по часам устройства (местное время).
  final DateTime when;

  /// Что открыть по нажатию, например `task:<id>` или `reminder:<id>`.
  final String payload;
}

/// Что разрешено приложению.
class NotificationStatus {
  const NotificationStatus({
    required this.notificationsAllowed,
    required this.exactAllowed,
  });

  final bool notificationsAllowed;

  /// Разрешены ли точные будильники (без него уведомление может опоздать).
  final bool exactAllowed;

  static const unknown = NotificationStatus(
    notificationsAllowed: true,
    exactAllowed: true,
  );
}

/// Слой уведомлений скрыт за интерфейсом, чтобы экраны и логика не
/// зависели от плагина и чтобы в тестах подставлять подделку.
abstract class NotificationScheduler {
  /// Вызывается при старте приложения.
  Future<void> init({required void Function(String payload) onOpen});

  /// Приложение запущено нажатием на уведомление: что открыть (или null).
  Future<String?> launchPayload();

  Future<NotificationStatus> status();

  /// Показывает системный запрос разрешения на уведомления.
  Future<bool> requestNotifications();

  /// Открывает системные настройки точных будильников.
  Future<void> requestExact();

  /// Заменяет все наши запланированные уведомления на [notices].
  /// Остальные уведомления приложения не затрагиваются.
  Future<void> replaceAll(List<ScheduledNotice> notices);

  /// Название и описание канала уведомлений на языке приложения (их видно
  /// в системных настройках телефона). Вызывается при запуске и смене языка.
  Future<void> setChannelText({required String name, required String description});

  /// Показывает уведомление сразу (проверка, что всё работает).
  Future<void> showNow({required String title, required String body});
}
