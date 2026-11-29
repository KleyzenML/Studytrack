import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

/// Режим планировщика.
enum PlannerMode { day, week, month }

/// Сетка месяца: всегда 6 недель по 7 дней (42 даты), чтобы высота
/// календаря не прыгала. [weekStart] — первый день недели: 1 — понедельник …
/// 7 — воскресенье.
List<LocalDate> monthGrid(int year, int month, {int weekStart = 1}) {
  final first = LocalDate(year, month, 1);
  // Сколько дней предыдущего месяца попадает в первую строку.
  final offset = (first.weekday - weekStart + 7) % 7;
  final start = first.addDays(-offset);
  return [for (var i = 0; i < 42; i++) start.addDays(i)];
}

/// Семь дней недели, в которую входит [date].
List<LocalDate> weekDays(LocalDate date, {int weekStart = 1}) {
  final offset = (date.weekday - weekStart + 7) % 7;
  final start = date.addDays(-offset);
  return [for (var i = 0; i < 7; i++) start.addDays(i)];
}

/// Сдвиг на [delta] месяцев. День месяца сохраняется, а если в новом
/// месяце такого числа нет (31-е), берётся последний день.
LocalDate addMonths(LocalDate date, int delta) {
  final total = date.year * 12 + (date.month - 1) + delta;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final day = date.day <= LocalDate.daysInMonth(year, month)
      ? date.day
      : LocalDate.daysInMonth(year, month);
  return LocalDate(year, month, day);
}

/// Невыполненные задачи по дням (для индикаторов календаря).
Map<LocalDate, List<Task>> activeTasksByDay(Iterable<Task> tasks) {
  final result = <LocalDate, List<Task>>{};
  for (final task in tasks) {
    final due = task.dueDate;
    if (due == null || !task.isTodo) continue;
    result.putIfAbsent(due, () => <Task>[]).add(task);
  }
  return result;
}

/// План одного дня.
class DayPlan {
  const DayPlan({
    required this.timed,
    required this.untimed,
    required this.done,
    required this.conflictIds,
  });

  /// Задачи со временем, по возрастанию времени.
  final List<Task> timed;

  /// Задачи дня без времени.
  final List<Task> untimed;

  /// Выполненные задачи этого дня.
  final List<Task> done;

  /// Задачи со временем, которые накладываются на соседние по длительности.
  final Set<String> conflictIds;

  bool get isEmpty => timed.isEmpty && untimed.isEmpty && done.isEmpty;
}

int _priorityRank(TaskPriority p) => switch (p) {
      TaskPriority.high => 0,
      TaskPriority.medium => 1,
      TaskPriority.low => 2,
    };

int _byPriorityThenCreated(Task a, Task b) {
  final byPriority = _priorityRank(a.priority).compareTo(_priorityRank(b.priority));
  if (byPriority != 0) return byPriority;
  final byCreated = a.createdAt.compareTo(b.createdAt);
  return byCreated != 0 ? byCreated : a.id.compareTo(b.id);
}

/// Задачи, у которых указана длительность, накладываются, если отрезки
/// [начало, начало + длительность) пересекаются. Без длительности задача
/// считается моментом и ни с чем не конфликтует.
Set<String> findConflicts(List<Task> timed) {
  final conflicts = <String>{};
  final withDuration = [
    for (final t in timed)
      if (t.dueMinutes != null && (t.plannedDurationMin ?? 0) > 0) t,
  ];
  for (var i = 0; i < withDuration.length; i++) {
    for (var j = i + 1; j < withDuration.length; j++) {
      final a = withDuration[i];
      final b = withDuration[j];
      final aStart = a.dueMinutes!;
      final aEnd = aStart + a.plannedDurationMin!;
      final bStart = b.dueMinutes!;
      final bEnd = bStart + b.plannedDurationMin!;
      if (aStart < bEnd && bStart < aEnd) {
        conflicts
          ..add(a.id)
          ..add(b.id);
      }
    }
  }
  return conflicts;
}

/// Собирает план дня [day] из всех задач.
DayPlan buildDayPlan(Iterable<Task> tasks, LocalDate day) {
  final timed = <Task>[];
  final untimed = <Task>[];
  final done = <Task>[];

  for (final task in tasks) {
    if (task.dueDate != day) continue;
    if (task.isTodo) {
      (task.dueMinutes == null ? untimed : timed).add(task);
    } else if (task.isDone) {
      done.add(task);
    }
  }

  timed.sort((a, b) {
    final byTime = a.dueMinutes!.compareTo(b.dueMinutes!);
    return byTime != 0 ? byTime : _byPriorityThenCreated(a, b);
  });
  untimed.sort(_byPriorityThenCreated);
  done.sort((a, b) {
    final byTime = (b.completedAt ?? b.updatedAt).compareTo(a.completedAt ?? a.updatedAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });

  return DayPlan(
    timed: timed,
    untimed: untimed,
    done: done,
    conflictIds: findConflicts(timed),
  );
}
