import 'package:studytrack/features/reminders/domain/reminder.dart';

abstract class RemindersRepository {
  /// Все напоминания (самостоятельные и привязанные к задачам),
  /// кроме привязанных к удалённым задачам. Обновляется само.
  Stream<List<Reminder>> watchReminders();

  Future<Reminder?> getReminder(String id);

  /// Создаёт или обновляет самостоятельное напоминание. Возвращает id.
  /// Неполный черновик отклоняется (ArgumentError).
  Future<String> save(ReminderDraft draft);

  Future<void> setEnabled(String id, {required bool enabled});

  Future<void> delete(String id);
}
