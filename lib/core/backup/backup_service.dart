/// Что видно о файле копии до восстановления.
class BackupPreview {
  const BackupPreview({
    required this.exportedAt,
    required this.schemaVersion,
    required this.counts,
  });

  final DateTime exportedAt;
  final int schemaVersion;

  /// Сколько живых (не из корзины) записей по таблицам.
  final Map<String, int> counts;

  int count(String table) => counts[table] ?? 0;

  int get notes => count('notes');
  int get tasks => count('tasks');
  int get journalEntries => count('journal_entries');
  int get letters => count('sealed_letters');
  int get goals => count('goals');
  int get achievements => count('achievements');
}

/// Резервная копия, восстановление и полное удаление данных.
abstract interface class BackupService {
  /// Все данные одним JSON. Настройки устройства в копию не входят.
  Future<String> exportJson();

  /// Проверяет файл и возвращает краткое содержание. Базу не трогает.
  /// Плохой файл — [BackupException].
  BackupPreview preview(String json);

  /// Заменяет все данные содержимым копии — целиком или никак: при любой
  /// ошибке прежние данные остаются нетронутыми.
  Future<void> restore(String json);

  /// Стирает все данные (включая корзину). Встроенные показатели
  /// создаются заново выключенными. Настройки устройства остаются.
  Future<void> deleteAll();
}
