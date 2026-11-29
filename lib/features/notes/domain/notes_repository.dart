import 'package:studytrack/features/notes/domain/note.dart';

/// Доступ к заметкам. Экраны работают только с этим интерфейсом
/// и ничего не знают о базе данных.
abstract class NotesRepository {
  /// Все не удалённые заметки с тегами. Обновляется сам при любых изменениях.
  Stream<List<Note>> watchNotes();

  /// Одна заметка или null, если её нет (или она удалена).
  Future<Note?> getNote(String id);

  /// Создаёт заметку (если [NoteDraft.id] не задан) или обновляет существующую.
  /// Возвращает идентификатор. Пустой черновик отклоняется (ArgumentError).
  Future<String> save(NoteDraft draft);

  /// Закрепление не меняет дату редактирования.
  Future<void> setPinned(String id, {required bool pinned});

  /// Мягкое удаление: заметка скрыта, но хранится [kDeletedRetention] дней.
  Future<void> softDelete(String id);

  Future<void> restore(String id);

  /// Окончательно удаляет то, что лежит в удалённых дольше [olderThan].
  /// Возвращает число удалённых заметок.
  Future<int> purgeDeleted({required Duration olderThan});

  Stream<List<NoteCategory>> watchCategories();

  /// Создаёт категорию. Если такая уже есть (без учёта регистра), возвращает её.
  Future<NoteCategory> createCategory(String name);

  /// false — имя пустое или уже занято другой категорией.
  Future<bool> renameCategory(String id, String name);

  /// Заметки остаются, просто теряют категорию.
  Future<void> deleteCategory(String id);
}
