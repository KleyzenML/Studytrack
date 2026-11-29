import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/tasks/domain/recurrence.dart';

/// Имена значений совпадают с тем, что хранится в базе (priority / status).
enum TaskPriority { low, medium, high }

enum TaskStatus { todo, done, cancelled }

/// Подзадача: один уровень вложенности, только название и отметка.
class Subtask {
  const Subtask({
    required this.id,
    required this.title,
    required this.isDone,
  });

  final String id;
  final String title;
  final bool isDone;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.dueMinutes,
    required this.plannedDurationMin,
    required this.priority,
    required this.status,
    required this.categoryId,
    required this.recurrence,
    required this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    this.subtasks = const [],
    this.remindAt,
  });

  final String id;
  final String title;
  final String description;

  /// Срок (день). null — задача без даты.
  final LocalDate? dueDate;

  /// Время суток в минутах от полуночи (9:30 → 570). null — без времени.
  final int? dueMinutes;

  /// Запланированная длительность — понадобится планировщику.
  final int? plannedDurationMin;

  final TaskPriority priority;
  final TaskStatus status;
  final String? categoryId;
  final Recurrence? recurrence;

  /// Когда отмечена выполненной (UTC).
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Subtask> subtasks;

  /// Когда напомнить (по часам устройства). null — без напоминания.
  final WallTime? remindAt;

  bool get isTodo => status == TaskStatus.todo;
  bool get isDone => status == TaskStatus.done;
  bool get isCancelled => status == TaskStatus.cancelled;

  int get doneSubtasks => subtasks.where((s) => s.isDone).length;
}

/// Подзадача в редакторе. [id] null — только что добавлена.
class SubtaskDraft {
  const SubtaskDraft({this.id, required this.title, this.isDone = false});

  final String? id;
  final String title;
  final bool isDone;

  SubtaskDraft copyWith({String? title, bool? isDone}) => SubtaskDraft(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );

  @override
  bool operator ==(Object other) =>
      other is SubtaskDraft &&
      other.id == id &&
      other.title == title &&
      other.isDone == isDone;

  @override
  int get hashCode => Object.hash(id, title, isDone);
}

/// Что не так с черновиком. Пока оно есть, сохранить нельзя.
enum TaskDraftProblem {
  noTitle,
  timeWithoutDate,
  repeatWithoutDate,
  repeatWithoutDays,
}

/// То, что пользователь ввёл в редакторе. [id] null — новая задача.
/// Статус в черновик не входит: его меняют отдельно (выполнить, отменить).
class TaskDraft {
  const TaskDraft({
    this.id,
    this.title = '',
    this.description = '',
    this.dueDate,
    this.dueMinutes,
    this.plannedDurationMin,
    this.priority = TaskPriority.medium,
    this.categoryId,
    this.recurrence,
    this.subtasks = const [],
    this.remindAt,
  });

  final String? id;
  final String title;
  final String description;
  final LocalDate? dueDate;
  final int? dueMinutes;
  final int? plannedDurationMin;
  final TaskPriority priority;
  final String? categoryId;
  final Recurrence? recurrence;
  final List<SubtaskDraft> subtasks;
  final WallTime? remindAt;

  /// Первая найденная проблема или null, если сохранять можно.
  TaskDraftProblem? get problem {
    if (title.trim().isEmpty) return TaskDraftProblem.noTitle;
    if (dueMinutes != null && dueDate == null) {
      return TaskDraftProblem.timeWithoutDate;
    }
    final rule = recurrence;
    if (rule != null) {
      if (dueDate == null) return TaskDraftProblem.repeatWithoutDate;
      if (!rule.isValid) return TaskDraftProblem.repeatWithoutDays;
    }
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (other is! TaskDraft) return false;
    if (other.subtasks.length != subtasks.length) return false;
    for (var i = 0; i < subtasks.length; i++) {
      if (other.subtasks[i] != subtasks[i]) return false;
    }
    return other.id == id &&
        other.title == title &&
        other.description == description &&
        other.dueDate == dueDate &&
        other.dueMinutes == dueMinutes &&
        other.plannedDurationMin == plannedDurationMin &&
        other.priority == priority &&
        other.categoryId == categoryId &&
        other.remindAt == remindAt &&
        other.recurrence == recurrence;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        dueDate,
        dueMinutes,
        plannedDurationMin,
        priority,
        categoryId,
        recurrence,
        remindAt,
        Object.hashAll(subtasks),
      );
}
