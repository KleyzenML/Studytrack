import 'dart:async';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/tasks_repository.dart';
import 'package:studytrack/shared/models/category_item.dart';

/// Задачи в памяти для виджет-тестов: настоящая база там не нужна.
class FakeTasksRepository implements TasksRepository {
  FakeTasksRepository({
    List<Task> tasks = const [],
    List<CategoryItem> categories = const [],
  }) {
    for (final task in tasks) {
      _tasks[task.id] = task;
    }
    _categories.addAll(categories);
  }

  final _tasks = <String, Task>{};
  final _deleted = <String>{};
  final _categories = <CategoryItem>[];
  final _changes = StreamController<void>.broadcast();

  int _clock = 0;
  int _nextId = 0;
  int saveCalls = 0;

  List<Task> get visibleTasks => [
        for (final task in _tasks.values)
          if (!_deleted.contains(task.id)) task,
      ];

  DateTime _tick() =>
      DateTime.utc(2026, 11, 15, 12).add(Duration(minutes: _clock++));

  void _notify() => _changes.add(null);

  @override
  Stream<List<Task>> watchTasks() {
    return Stream<List<Task>>.multi((controller) {
      controller.add(visibleTasks);
      final subscription =
          _changes.stream.listen((_) => controller.add(visibleTasks));
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<Task?> getTask(String id) async =>
      _deleted.contains(id) ? null : _tasks[id];

  @override
  Future<String> save(TaskDraft draft) async {
    if (draft.problem != null) throw ArgumentError('problem');
    saveCalls++;
    final now = _tick();
    final id = draft.id ?? 'task-${++_nextId}';
    final existing = _tasks[id];
    _tasks[id] = Task(
      id: id,
      title: draft.title.trim(),
      description: draft.description,
      dueDate: draft.dueDate,
      dueMinutes: draft.dueMinutes,
      plannedDurationMin: draft.plannedDurationMin,
      priority: draft.priority,
      status: existing?.status ?? TaskStatus.todo,
      categoryId: draft.categoryId,
      recurrence: draft.recurrence,
      remindAt: draft.remindAt,
      completedAt: existing?.completedAt,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      subtasks: [
        for (final s in draft.subtasks)
          if (s.title.trim().isNotEmpty)
            Subtask(
              id: s.id ?? 'sub-${++_nextId}',
              title: s.title.trim(),
              isDone: s.isDone,
            ),
      ],
    );
    _notify();
    return id;
  }

  @override
  Future<LocalDate?> setStatus(String id, TaskStatus status) async {
    final t = _tasks[id];
    if (t == null) return null;
    _tasks[id] = Task(
      id: t.id,
      title: t.title,
      description: t.description,
      dueDate: t.dueDate,
      dueMinutes: t.dueMinutes,
      plannedDurationMin: t.plannedDurationMin,
      priority: t.priority,
      status: status,
      categoryId: t.categoryId,
      recurrence: t.recurrence,
      remindAt: t.remindAt,
      completedAt: status == TaskStatus.done ? _tick() : null,
      createdAt: t.createdAt,
      updatedAt: _tick(),
      subtasks: t.subtasks,
    );
    _notify();
    return null;
  }

  @override
  Future<void> reschedule(Iterable<String> ids, LocalDate date) async {
    for (final id in ids) {
      final t = _tasks[id];
      if (t == null) continue;
      _tasks[id] = Task(
        id: t.id,
        title: t.title,
        description: t.description,
        dueDate: date,
        dueMinutes: t.dueMinutes,
        plannedDurationMin: t.plannedDurationMin,
        priority: t.priority,
        status: t.status,
        categoryId: t.categoryId,
        recurrence: t.recurrence,
        remindAt: t.remindAt,
        completedAt: t.completedAt,
        createdAt: t.createdAt,
        updatedAt: _tick(),
        subtasks: t.subtasks,
      );
    }
    _notify();
  }

  @override
  Future<void> setSchedule(
    String id, {
    required int? dueMinutes,
    required int? durationMin,
  }) async {
    final t = _tasks[id];
    if (t == null) return;
    if (dueMinutes != null && t.dueDate == null) throw ArgumentError('no date');
    _tasks[id] = Task(
      id: t.id,
      title: t.title,
      description: t.description,
      dueDate: t.dueDate,
      dueMinutes: dueMinutes,
      plannedDurationMin: durationMin,
      priority: t.priority,
      status: t.status,
      categoryId: t.categoryId,
      recurrence: t.recurrence,
      remindAt: t.remindAt,
      completedAt: t.completedAt,
      createdAt: t.createdAt,
      updatedAt: _tick(),
      subtasks: t.subtasks,
    );
    _notify();
  }

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    _deleted.remove(id);
    _notify();
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async => 0;

  @override
  Stream<List<CategoryItem>> watchCategories() {
    return Stream<List<CategoryItem>>.multi((controller) {
      controller.add(List.of(_categories));
      final subscription =
          _changes.stream.listen((_) => controller.add(List.of(_categories)));
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<CategoryItem> createCategory(String name) async {
    final clean = name.trim();
    for (final c in _categories) {
      if (c.name.toLowerCase() == clean.toLowerCase()) return c;
    }
    final c = CategoryItem(id: 'cat-${_categories.length + 1}', name: clean);
    _categories.add(c);
    _notify();
    return c;
  }

  @override
  Future<bool> renameCategory(String id, String name) async {
    final i = _categories.indexWhere((c) => c.id == id);
    if (i < 0 || name.trim().isEmpty) return false;
    _categories[i] = CategoryItem(id: id, name: name.trim());
    _notify();
    return true;
  }

  @override
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    _notify();
  }
}
