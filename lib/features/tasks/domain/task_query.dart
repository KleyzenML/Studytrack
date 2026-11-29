import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

/// Невыполненные задачи, разложенные по срокам, плюс сделанное сегодня.
class TaskSections {
  const TaskSections({
    required this.overdue,
    required this.today,
    required this.upcoming,
    required this.noDate,
    required this.doneToday,
  });

  /// Срок раньше сегодняшнего дня. Показывается нейтрально («Ранее»).
  final List<Task> overdue;
  final List<Task> today;
  final List<Task> upcoming;
  final List<Task> noDate;
  final List<Task> doneToday;

  bool get hasActive =>
      overdue.isNotEmpty ||
      today.isNotEmpty ||
      upcoming.isNotEmpty ||
      noDate.isNotEmpty;
}

LocalDate _defaultLocalDateOf(DateTime moment) {
  return LocalDate.fromDateTime(moment.toLocal());
}

int _priorityRank(TaskPriority priority) => switch (priority) {
      TaskPriority.high => 0,
      TaskPriority.medium => 1,
      TaskPriority.low => 2,
    };

/// Порядок активных задач: по дате, затем по времени (без времени — в
/// конце дня), затем важные раньше, затем старые раньше.
int compareActiveTasks(Task a, Task b) {
  final aDate = a.dueDate;
  final bDate = b.dueDate;
  if (aDate != null && bDate != null) {
    final byDate = aDate.compareTo(bDate);
    if (byDate != 0) return byDate;
  } else if (aDate != null) {
    return -1; // с датой — раньше, чем без даты
  } else if (bDate != null) {
    return 1;
  }

  final aTime = a.dueMinutes;
  final bTime = b.dueMinutes;
  if (aTime != null && bTime != null) {
    final byTime = aTime.compareTo(bTime);
    if (byTime != 0) return byTime;
  } else if (aTime != null) {
    return -1;
  } else if (bTime != null) {
    return 1;
  }

  final byPriority = _priorityRank(a.priority).compareTo(_priorityRank(b.priority));
  if (byPriority != 0) return byPriority;
  final byCreated = a.createdAt.compareTo(b.createdAt);
  if (byCreated != 0) return byCreated;
  return a.id.compareTo(b.id);
}

/// Раскладывает задачи по секциям. [localDateOf] переводит момент
/// выполнения в календарный день пользователя (в тестах можно подменить).
TaskSections sectionizeTasks(
  Iterable<Task> tasks,
  LocalDate today, {
  LocalDate Function(DateTime moment)? localDateOf,
}) {
  final toDate = localDateOf ?? _defaultLocalDateOf;

  final overdue = <Task>[];
  final todayTasks = <Task>[];
  final upcoming = <Task>[];
  final noDate = <Task>[];
  final doneToday = <Task>[];

  for (final task in tasks) {
    if (task.isTodo) {
      final due = task.dueDate;
      if (due == null) {
        noDate.add(task);
      } else if (due < today) {
        overdue.add(task);
      } else if (due == today) {
        todayTasks.add(task);
      } else {
        upcoming.add(task);
      }
    } else if (task.isDone) {
      final completed = task.completedAt;
      if (completed != null && toDate(completed) == today) {
        doneToday.add(task);
      }
    }
  }

  overdue.sort(compareActiveTasks);
  todayTasks.sort(compareActiveTasks);
  upcoming.sort(compareActiveTasks);
  noDate.sort(compareActiveTasks);
  doneToday.sort(
    (a, b) => (b.completedAt ?? b.updatedAt).compareTo(a.completedAt ?? a.updatedAt),
  );

  return TaskSections(
    overdue: overdue,
    today: todayTasks,
    upcoming: upcoming,
    noDate: noDate,
    doneToday: doneToday,
  );
}

/// Оставляет задачи выбранной категории (null — все).
List<Task> filterTasksByCategory(Iterable<Task> tasks, String? categoryId) {
  if (categoryId == null) return tasks.toList();
  return tasks.where((task) => task.categoryId == categoryId).toList();
}

/// Выполненные или отменённые: недавние сверху.
List<Task> closedTasks(Iterable<Task> tasks, TaskStatus status) {
  assert(status != TaskStatus.todo, 'Для активных задач есть sectionizeTasks');
  final result = tasks.where((task) => task.status == status).toList()
    ..sort((a, b) {
      final aMoment = a.completedAt ?? a.updatedAt;
      final bMoment = b.completedAt ?? b.updatedAt;
      final byMoment = bMoment.compareTo(aMoment);
      return byMoment != 0 ? byMoment : a.id.compareTo(b.id);
    });
  return result;
}
