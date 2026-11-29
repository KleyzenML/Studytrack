import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/shared/models/category_item.dart';

/// Доступ к задачам. Экраны работают только с этим интерфейсом и ничего
/// не знают о базе данных.
abstract class TasksRepository {
  /// Все не удалённые задачи верхнего уровня, с подзадачами внутри.
  /// Обновляется само при любых изменениях.
  Stream<List<Task>> watchTasks();

  Future<Task?> getTask(String id);

  /// Создаёт задачу (если [TaskDraft.id] не задан) или обновляет и
  /// синхронизирует подзадачи. Возвращает идентификатор. Неполный черновик
  /// ([TaskDraft.problem] != null) отклоняется (ArgumentError).
  Future<String> save(TaskDraft draft);

  /// Меняет статус. Если выполнена повторяющаяся задача, создаётся следующая,
  /// и возвращается её дата. При возврате в «к выполнению» лишняя следующая
  /// задача убирается. В остальных случаях возвращает null.
  Future<LocalDate?> setStatus(String id, TaskStatus status);

  /// Переносит задачи на [date] (время и остальное не меняется).
  Future<void> reschedule(Iterable<String> ids, LocalDate date);

  /// Время суток и длительность задачи (для плана дня). null — убрать.
  /// Время можно задать только задаче с датой (иначе ArgumentError).
  Future<void> setSchedule(
    String id, {
    required int? dueMinutes,
    required int? durationMin,
  });

  /// Мягкое удаление: задача скрыта, но хранится 30 дней.
  Future<void> softDelete(String id);

  Future<void> restore(String id);

  /// Окончательно удаляет то, что лежит в удалённых дольше [olderThan].
  Future<int> purgeDeleted({required Duration olderThan});

  Stream<List<CategoryItem>> watchCategories();

  /// Создаёт категорию. Если такая уже есть (без учёта регистра), возвращает её.
  Future<CategoryItem> createCategory(String name);

  /// false — имя пустое или уже занято другой категорией.
  Future<bool> renameCategory(String id, String name);

  /// Задачи остаются, просто теряют категорию.
  Future<void> deleteCategory(String id);
}
