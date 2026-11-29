import 'package:studytrack/features/journal/domain/journal_entry.dart';

abstract class JournalRepository {
  /// Все не удалённые записи. Обновляется сам при любых изменениях.
  Stream<List<JournalEntry>> watchEntries();

  Future<JournalEntry?> getEntry(String id);

  /// Сохраняет запись и возвращает её идентификатор. Пустую запись не
  /// принимает (ArgumentError). Вторая структурированная запись на тот же
  /// день — [StructuredEntryExistsException].
  Future<String> save(JournalDraft draft);

  Future<void> softDelete(String id);

  /// Возвращает удалённую запись. false — нельзя: на этот день уже есть
  /// другая структурированная запись.
  Future<bool> restore(String id);

  /// Окончательно стирает записи, удалённые раньше, чем [olderThan] назад.
  Future<int> purgeDeleted({required Duration olderThan});
}
