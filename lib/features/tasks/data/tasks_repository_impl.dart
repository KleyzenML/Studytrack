import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/text_utils.dart';
import 'package:studytrack/core/database/notification_ids.dart';
import 'package:studytrack/core/utils/uuid.dart';
import 'package:studytrack/core/utils/wall_time.dart';
// Классы базы данных называются так же (Task, Category), поэтому доменные
// типы подключены с приставкой domain.
import 'package:studytrack/shared/models/recurrence.dart';
import 'package:studytrack/features/tasks/domain/task.dart' as domain;
import 'package:studytrack/features/tasks/domain/tasks_repository.dart';
import 'package:studytrack/shared/models/category_item.dart';

const int kTaskCategoryNameMax = 40;

/// Хранит задачи и подзадачи в таблице tasks (подзадача — строка с
/// parent_id) и категории задач в categories (kind = 'task').
class TasksRepositoryImpl implements TasksRepository {
  TasksRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const _taskKind = 'task';

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  LocalDate _today() => LocalDate.fromDateTime(_clock().toLocal());

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  // ------------------------------------------------------------ преобразования

  static String _formatMinutes(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static int? _parseMinutes(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  static LocalDate? _parseDate(String? raw) {
    if (raw == null) return null;
    try {
      return LocalDate.parse(raw);
    } catch (_) {
      // Повреждённая дата в базе — задача просто считается «без даты».
      return null;
    }
  }

  static domain.TaskPriority _priorityOf(String raw) =>
      domain.TaskPriority.values.asNameMap()[raw] ?? domain.TaskPriority.medium;

  static domain.TaskStatus _statusOf(String raw) =>
      domain.TaskStatus.values.asNameMap()[raw] ?? domain.TaskStatus.todo;

  domain.Task _toDomain(
    Task row,
    List<domain.Subtask> subtasks, {
    WallTime? remindAt,
  }) {
    return domain.Task(
      id: row.id,
      title: row.title,
      description: row.description,
      dueDate: _parseDate(row.dueDate),
      dueMinutes: _parseMinutes(row.dueTime),
      plannedDurationMin: row.plannedDurationMin,
      priority: _priorityOf(row.priority),
      status: _statusOf(row.status),
      categoryId: row.categoryId,
      recurrence: Recurrence.tryParse(row.recurrence),
      completedAt:
          row.completedAt == null ? null : _fromMs(row.completedAt!),
      createdAt: _fromMs(row.createdAt),
      updatedAt: _fromMs(row.updatedAt),
      subtasks: subtasks,
      remindAt: remindAt,
    );
  }

  static WallTime? _parseWall(String? raw) {
    if (raw == null) return null;
    try {
      return WallTime.parse(raw);
    } catch (_) {
      return null;
    }
  }

  domain.Subtask _subtaskOf(Task row) => domain.Subtask(
        id: row.id,
        title: row.title,
        isDone: row.status == 'done',
      );

  int _byCreated(Task a, Task b) {
    final byTime = a.createdAt.compareTo(b.createdAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }

  List<domain.Task> _group(List<Task> rows, Map<String, WallTime> reminders) {
    final children = <String, List<Task>>{};
    final tops = <Task>[];
    for (final row in rows) {
      final parent = row.parentId;
      if (parent == null) {
        tops.add(row);
      } else {
        children.putIfAbsent(parent, () => <Task>[]).add(row);
      }
    }
    return [
      for (final top in tops)
        _toDomain(
          top,
          [
            for (final child in (children[top.id] ?? <Task>[])..sort(_byCreated))
              _subtaskOf(child),
          ],
          remindAt: reminders[top.id],
        ),
    ];
  }

  // ------------------------------------------------------------------ задачи

  @override
  Stream<List<domain.Task>> watchTasks() {
    final query = _db.select(_db.tasks)..where((t) => t.deletedAt.isNull());
    // Подзадачи удалённой задачи остаются без родителя в выборке и
    // отбрасываются в _group (родителя в списке нет).
    return query.watch().asyncMap((rows) async => _group(rows, await _reminderTimes()));
  }

  /// Время напоминаний, привязанных к задачам: id задачи → время.
  Future<Map<String, WallTime>> _reminderTimes() async {
    final rows = await (_db.select(_db.reminders)
          ..where((r) => r.taskId.isNotNull()))
        .get();
    final result = <String, WallTime>{};
    for (final row in rows) {
      final time = _parseWall(row.remindLocal);
      if (time != null) result[row.taskId!] = time;
    }
    return result;
  }

  @override
  Future<domain.Task?> getTask(String id) async {
    final row = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.id.equals(id) & t.deletedAt.isNull() & t.parentId.isNull(),
          ))
        .getSingleOrNull();
    if (row == null) return null;
    final children = await (_db.select(_db.tasks)
          ..where((t) => t.parentId.equals(id)))
        .get();
    children.sort(_byCreated);
    final reminder = await (_db.select(_db.reminders)
          ..where((r) => r.taskId.equals(id)))
        .getSingleOrNull();
    return _toDomain(
      row,
      [for (final c in children) _subtaskOf(c)],
      remindAt: _parseWall(reminder?.remindLocal),
    );
  }

  @override
  Future<String> save(domain.TaskDraft draft) async {
    if (draft.problem != null) {
      throw ArgumentError('Задачу нельзя сохранить: ${draft.problem}');
    }

    final now = _nowMs();
    final id = draft.id ?? newId();
    final title = draft.title.trim();
    final dueDate = draft.dueDate?.toIso();
    final dueTime = draft.dueMinutes == null
        ? null
        : _formatMinutes(draft.dueMinutes!);

    // Запоминаем исходное число месяца, чтобы «31-е» не скатывалось в «28-е».
    var rule = draft.recurrence;
    if (rule != null &&
        rule.type == RecurrenceType.monthly &&
        rule.dayOfMonth == null &&
        draft.dueDate != null) {
      rule = rule.withDayOfMonth(draft.dueDate!.day);
    }

    await _db.transaction(() async {
      final existing = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: id,
                title: title,
                description: Value(draft.description),
                dueDate: Value(dueDate),
                dueTime: Value(dueTime),
                plannedDurationMin: Value(draft.plannedDurationMin),
                priority: Value(draft.priority.name),
                categoryId: Value(draft.categoryId),
                recurrence: Value(rule?.toJson()),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        // spawnedId сохраняем: он принадлежит истории, а не редактору.
        final spawned = Recurrence.tryParse(existing.recurrence)?.spawnedId;
        final stored = rule?.withSpawned(spawned);
        await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
          TasksCompanion(
            title: Value(title),
            description: Value(draft.description),
            dueDate: Value(dueDate),
            dueTime: Value(dueTime),
            plannedDurationMin: Value(draft.plannedDurationMin),
            priority: Value(draft.priority.name),
            categoryId: Value(draft.categoryId),
            recurrence: Value(stored?.toJson()),
            updatedAt: Value(now),
          ),
        );
      }
      await _syncSubtasks(id, draft.subtasks, now);
      await _syncReminder(id, title, draft.remindAt, now);
    });
    return id;
  }

  /// У задачи не больше одного напоминания: создаём, обновляем или убираем.
  Future<void> _syncReminder(
    String taskId,
    String title,
    WallTime? remindAt,
    int now,
  ) async {
    final existing = await (_db.select(_db.reminders)
          ..where((r) => r.taskId.equals(taskId)))
        .getSingleOrNull();

    if (remindAt == null) {
      if (existing != null) {
        await (_db.delete(_db.reminders)..where((r) => r.id.equals(existing.id)))
            .go();
      }
      return;
    }

    if (existing == null) {
      await _db.into(_db.reminders).insert(
            RemindersCompanion.insert(
              id: newId(),
              taskId: Value(taskId),
              title: title,
              remindLocal: remindAt.toIso(),
              notificationId: await nextNotificationId(_db),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.reminders)..where((r) => r.id.equals(existing.id)))
          .write(
        RemindersCompanion(
          title: Value(title),
          remindLocal: Value(remindAt.toIso()),
          updatedAt: Value(now),
        ),
      );
    }
  }

  Future<void> _syncSubtasks(
    String parentId,
    List<domain.SubtaskDraft> drafts,
    int now,
  ) async {
    final clean = [
      for (final d in drafts)
        if (d.title.trim().isNotEmpty) d.copyWith(title: d.title.trim()),
    ];

    final existing = await (_db.select(_db.tasks)
          ..where((t) => t.parentId.equals(parentId)))
        .get();
    final keepIds = {
      for (final d in clean)
        if (d.id != null) d.id!,
    };

    for (final row in existing) {
      if (!keepIds.contains(row.id)) {
        await (_db.delete(_db.tasks)..where((t) => t.id.equals(row.id))).go();
      }
    }

    final existingIds = {for (final row in existing) row.id};
    for (var i = 0; i < clean.length; i++) {
      final d = clean[i];
      final status = d.isDone ? 'done' : 'todo';
      if (d.id != null && existingIds.contains(d.id)) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(d.id!))).write(
          TasksCompanion(
            title: Value(d.title),
            status: Value(status),
            completedAt: Value<int?>(d.isDone ? now : null),
            updatedAt: Value(now),
          ),
        );
      } else {
        // createdAt со сдвигом на индекс сохраняет порядок подзадач.
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: newId(),
                parentId: Value(parentId),
                title: d.title,
                status: Value(status),
                completedAt: Value<int?>(d.isDone ? now : null),
                createdAt: now + i,
                updatedAt: now,
              ),
            );
      }
    }
  }

  @override
  Future<LocalDate?> setStatus(String id, domain.TaskStatus status) {
    return _db.transaction<LocalDate?>(() async {
      final row = await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;

      final now = _nowMs();
      final wasDone = row.status == 'done';
      final becomesDone = status == domain.TaskStatus.done;

      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          status: Value(status.name),
          completedAt: Value<int?>(becomesDone ? now : null),
          updatedAt: Value(now),
        ),
      );

      // Подзадачи — просто отметки, повторение к ним не относится.
      if (row.parentId != null) return null;

      final rule = Recurrence.tryParse(row.recurrence);
      if (rule == null) return null;

      if (becomesDone && !wasDone) {
        return _spawnNext(row, rule, now);
      }
      if (wasDone && status == domain.TaskStatus.todo) {
        await _withdrawSpawned(row, rule);
      }
      return null;
    });
  }

  Future<LocalDate?> _spawnNext(Task row, Recurrence rule, int now) async {
    final due = _parseDate(row.dueDate);
    if (due == null) return null;

    // Уже создавали следующую и она на месте — второй не нужно.
    final previous = rule.spawnedId;
    if (previous != null) {
      final alive = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(previous) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (alive != null) return null;
    }

    final next = nextOccurrence(rule, due, _today());
    if (next == null) return null;

    final nextId = newId();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: nextId,
            title: row.title,
            description: Value(row.description),
            dueDate: Value(next.toIso()),
            dueTime: Value(row.dueTime),
            plannedDurationMin: Value(row.plannedDurationMin),
            priority: Value(row.priority),
            categoryId: Value(row.categoryId),
            recurrence: Value(rule.withSpawned(null).toJson()),
            createdAt: now,
            updatedAt: now,
          ),
        );

    // Подзадачи переносятся без отметок.
    final children = await (_db.select(_db.tasks)
          ..where((t) => t.parentId.equals(row.id)))
        .get();
    children.sort(_byCreated);
    for (var i = 0; i < children.length; i++) {
      await _db.into(_db.tasks).insert(
            TasksCompanion.insert(
              id: newId(),
              parentId: Value(nextId),
              title: children[i].title,
              createdAt: now + i,
              updatedAt: now,
            ),
          );
    }

    // Напоминание переходит на следующую задачу с тем же сдвигом по дням.
    final reminder = await (_db.select(_db.reminders)
          ..where((r) => r.taskId.equals(row.id)))
        .getSingleOrNull();
    final remindAt = _parseWall(reminder?.remindLocal);
    if (remindAt != null) {
      final shift = due.daysUntil(next);
      await _syncReminder(
        nextId,
        row.title,
        remindAt.withDate(remindAt.date.addDays(shift)),
        now,
      );
    }

    await (_db.update(_db.tasks)..where((t) => t.id.equals(row.id))).write(
      TasksCompanion(recurrence: Value(rule.withSpawned(nextId).toJson())),
    );
    return next;
  }

  /// Выполнение отменили: убираем следующую задачу, если её ещё не трогали.
  Future<void> _withdrawSpawned(Task row, Recurrence rule) async {
    final spawnedId = rule.spawnedId;
    if (spawnedId == null) return;

    final spawned = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(spawnedId)))
        .getSingleOrNull();
    if (spawned != null && spawned.status == 'todo') {
      // Дочерние строки удалятся каскадом.
      await (_db.delete(_db.tasks)..where((t) => t.id.equals(spawnedId))).go();
    }
    await (_db.update(_db.tasks)..where((t) => t.id.equals(row.id))).write(
      TasksCompanion(recurrence: Value(rule.withSpawned(null).toJson())),
    );
  }

  @override
  Future<void> reschedule(Iterable<String> ids, LocalDate date) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await (_db.update(_db.tasks)..where((t) => t.id.isIn(list))).write(
      TasksCompanion(
        dueDate: Value(date.toIso()),
        updatedAt: Value(_nowMs()),
      ),
    );
  }

  @override
  Future<void> setSchedule(
    String id, {
    required int? dueMinutes,
    required int? durationMin,
  }) async {
    if (dueMinutes != null && (dueMinutes < 0 || dueMinutes >= 24 * 60)) {
      throw ArgumentError('Время вне суток: $dueMinutes');
    }
    if (durationMin != null && durationMin <= 0) {
      throw ArgumentError('Длительность должна быть больше нуля');
    }

    await _db.transaction(() async {
      final row = await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return;
      if (dueMinutes != null && row.dueDate == null) {
        throw ArgumentError('У задачи нет даты, время задать нельзя');
      }
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          dueTime: Value(dueMinutes == null ? null : _formatMinutes(dueMinutes)),
          plannedDurationMin: Value(durationMin),
          updatedAt: Value(_nowMs()),
        ),
      );
    });
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(deletedAt: Value<int?>(_nowMs())),
    );
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      const TasksCompanion(deletedAt: Value<int?>(null)),
    );
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async {
    final cutoff = _clock().toUtc().subtract(olderThan).millisecondsSinceEpoch;
    return (_db.delete(_db.tasks)
          ..where((t) => t.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  // -------------------------------------------------------------- категории

  @override
  Stream<List<CategoryItem>> watchCategories() {
    final query = _db.select(_db.categories)
      ..where((c) => c.kind.equals(_taskKind))
      ..orderBy([
        (c) => OrderingTerm.asc(c.sortOrder),
        (c) => OrderingTerm.asc(c.name),
      ]);
    return query.watch().map(
          (rows) => [
            for (final row in rows) CategoryItem(id: row.id, name: row.name),
          ],
        );
  }

  Future<List<Category>> _taskCategories() {
    return (_db.select(_db.categories)..where((c) => c.kind.equals(_taskKind)))
        .get();
  }

  @override
  Future<CategoryItem> createCategory(String name) async {
    final clean = normalizeName(name, maxLength: kTaskCategoryNameMax);
    if (clean.isEmpty) {
      throw ArgumentError('Название категории не может быть пустым');
    }

    final all = await _taskCategories();
    final folded = foldText(clean);
    for (final category in all) {
      if (foldText(category.name) == folded) {
        return CategoryItem(id: category.id, name: category.name);
      }
    }

    final nextOrder =
        all.fold<int>(-1, (maxOrder, c) => math.max(maxOrder, c.sortOrder)) + 1;
    final id = newId();
    await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            kind: _taskKind,
            name: clean,
            sortOrder: Value(nextOrder),
          ),
        );
    return CategoryItem(id: id, name: clean);
  }

  @override
  Future<bool> renameCategory(String id, String name) async {
    final clean = normalizeName(name, maxLength: kTaskCategoryNameMax);
    if (clean.isEmpty) return false;

    final all = await _taskCategories();
    final folded = foldText(clean);
    final taken = all.any((c) => c.id != id && foldText(c.name) == folded);
    if (taken) return false;

    await (_db.update(_db.categories)
          ..where((c) => c.id.equals(id) & c.kind.equals(_taskKind)))
        .write(CategoriesCompanion(name: Value(clean)));
    return true;
  }

  @override
  Future<void> deleteCategory(String id) async {
    // Внешний ключ ON DELETE SET NULL: задачи остаются без категории.
    await (_db.delete(_db.categories)
          ..where((c) => c.id.equals(id) & c.kind.equals(_taskKind)))
        .go();
  }
}
