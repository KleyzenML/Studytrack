import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/task_query.dart';
import 'package:studytrack/features/tasks/domain/tasks_repository.dart';
import 'package:studytrack/shared/models/category_item.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

// todayProvider теперь общий (shared); ссылки на него из задач остаются рабочими.
export 'package:studytrack/shared/providers/today_provider.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepositoryImpl(ref.watch(databaseProvider));
});

/// Все не удалённые задачи. Сам обновляется при любых изменениях в базе.
final allTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(tasksRepositoryProvider).watchTasks();
});

final taskCategoriesProvider = StreamProvider<List<CategoryItem>>((ref) {
  return ref.watch(tasksRepositoryProvider).watchCategories();
});

/// Какая вкладка списка выбрана.
enum TaskTab { active, done, cancelled }

final taskTabProvider = NotifierProvider<TaskTabController, TaskTab>(
  TaskTabController.new,
);

class TaskTabController extends Notifier<TaskTab> {
  @override
  TaskTab build() => TaskTab.active;

  void select(TaskTab tab) => state = tab;
}

/// Выбранная категория-фильтр (null — все).
final taskCategoryFilterProvider =
    NotifierProvider<TaskCategoryFilterController, String?>(
  TaskCategoryFilterController.new,
);

class TaskCategoryFilterController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

/// Фильтр с поправкой: удалённую категорию считаем снятой.
final effectiveTaskCategoryProvider = Provider<String?>((ref) {
  final id = ref.watch(taskCategoryFilterProvider);
  final categories = ref.watch(taskCategoriesProvider).value;
  if (id != null && categories != null && !categories.any((c) => c.id == id)) {
    return null;
  }
  return id;
});

final _filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final categoryId = ref.watch(effectiveTaskCategoryProvider);
  return ref.watch(allTasksProvider).whenData(
        (tasks) => filterTasksByCategory(tasks, categoryId),
      );
});

/// Активные задачи по секциям (с учётом категории).
final taskSectionsProvider = Provider<AsyncValue<TaskSections>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(_filteredTasksProvider).whenData(
        (tasks) => sectionizeTasks(tasks, today),
      );
});

/// Выполненные задачи (с учётом категории).
final doneTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  return ref.watch(_filteredTasksProvider).whenData(
        (tasks) => closedTasks(tasks, TaskStatus.done),
      );
});

/// Отменённые задачи (с учётом категории).
final cancelledTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  return ref.watch(_filteredTasksProvider).whenData(
        (tasks) => closedTasks(tasks, TaskStatus.cancelled),
      );
});
