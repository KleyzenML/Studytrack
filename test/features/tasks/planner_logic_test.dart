import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/planner_logic.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

Task make(
  String id, {
  LocalDate? due,
  int? minutes,
  int? duration,
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? completedAt,
  int created = 0,
}) {
  final time = DateTime.utc(2026, 11, 1, 12, created);
  return Task(
    id: id,
    title: id,
    description: '',
    dueDate: due,
    dueMinutes: minutes,
    plannedDurationMin: duration,
    priority: priority,
    status: status,
    categoryId: null,
    recurrence: null,
    completedAt: completedAt,
    createdAt: time,
    updatedAt: time,
  );
}

void main() {
  group('monthGrid', () {
    test('всегда 42 даты, неделя с понедельника', () {
      final grid = monthGrid(2026, 11); // 1 ноября 2026 — воскресенье
      expect(grid, hasLength(42));
      expect(grid.first, LocalDate(2026, 10, 26)); // понедельник
      expect(grid.first.weekday, 1);
      expect(grid.contains(LocalDate(2026, 11, 1)), isTrue);
      expect(grid.contains(LocalDate(2026, 11, 30)), isTrue);
    });

    test('неделя с воскресенья', () {
      final grid = monthGrid(2026, 11, weekStart: 7);
      expect(grid.first, LocalDate(2026, 11, 1));
      expect(grid.first.weekday, 7);
    });

    test('месяц, который начинается с понедельника, не сдвигается', () {
      final grid = monthGrid(2026, 6); // 1 июня 2026 — понедельник
      expect(grid.first, LocalDate(2026, 6, 1));
    });

    test('даты идут подряд без пропусков', () {
      final grid = monthGrid(2028, 2); // високосный
      for (var i = 1; i < grid.length; i++) {
        expect(grid[i - 1].daysUntil(grid[i]), 1);
      }
      expect(grid.contains(LocalDate(2028, 2, 29)), isTrue);
    });
  });

  test('weekDays: семь дней вокруг выбранной даты', () {
    final days = weekDays(LocalDate(2026, 11, 18)); // среда
    expect(days.first, LocalDate(2026, 11, 16));
    expect(days.last, LocalDate(2026, 11, 22));
    expect(weekDays(LocalDate(2026, 11, 22)).first, LocalDate(2026, 11, 16));
    expect(weekDays(LocalDate(2026, 11, 22), weekStart: 7).first,
        LocalDate(2026, 11, 22));
  });

  group('addMonths', () {
    test('сохраняет число', () {
      expect(addMonths(LocalDate(2026, 11, 18), 1), LocalDate(2026, 12, 18));
      expect(addMonths(LocalDate(2026, 11, 18), -1), LocalDate(2026, 10, 18));
    });

    test('через границу года', () {
      expect(addMonths(LocalDate(2026, 12, 5), 1), LocalDate(2027, 1, 5));
      expect(addMonths(LocalDate(2026, 1, 5), -1), LocalDate(2025, 12, 5));
      expect(addMonths(LocalDate(2026, 1, 5), 14), LocalDate(2027, 3, 5));
    });

    test('31-е в коротком месяце → последний день', () {
      expect(addMonths(LocalDate(2026, 1, 31), 1), LocalDate(2026, 2, 28));
      expect(addMonths(LocalDate(2028, 1, 31), 1), LocalDate(2028, 2, 29));
      expect(addMonths(LocalDate(2026, 3, 31), -1), LocalDate(2026, 2, 28));
    });
  });

  test('activeTasksByDay: только невыполненные с датой', () {
    final d = LocalDate(2026, 11, 18);
    final map = activeTasksByDay([
      make('a', due: d),
      make('b', due: d),
      make('c', due: d, status: TaskStatus.done),
      make('d', due: d, status: TaskStatus.cancelled),
      make('e'),
    ]);
    expect(map.keys, [d]);
    expect(map[d]!.map((t) => t.id), ['a', 'b']);
  });

  group('buildDayPlan', () {
    final day = LocalDate(2026, 11, 18);

    test('делит на по времени, без времени и выполненные', () {
      final plan = buildDayPlan([
        make('late', due: day, minutes: 15 * 60),
        make('early', due: day, minutes: 8 * 60),
        make('free', due: day),
        make('done', due: day, status: TaskStatus.done, completedAt: DateTime.utc(2026, 11, 18, 5)),
        make('cancelled', due: day, status: TaskStatus.cancelled),
        make('other', due: day.addDays(1), minutes: 600),
        make('nodate'),
      ], day);

      expect(plan.timed.map((t) => t.id), ['early', 'late']);
      expect(plan.untimed.map((t) => t.id), ['free']);
      expect(plan.done.map((t) => t.id), ['done']);
      expect(plan.isEmpty, isFalse);
    });

    test('пустой день', () {
      expect(buildDayPlan([make('x', due: day.addDays(3))], day).isEmpty, isTrue);
    });

    test('в одно время: важные раньше', () {
      final plan = buildDayPlan([
        make('low', due: day, minutes: 600, priority: TaskPriority.low),
        make('high', due: day, minutes: 600, priority: TaskPriority.high),
      ], day);
      expect(plan.timed.map((t) => t.id), ['high', 'low']);
    });
  });

  group('findConflicts', () {
    test('пересечение отрезков', () {
      final conflicts = findConflicts([
        make('a', minutes: 600, duration: 60), // 10:00–11:00
        make('b', minutes: 630, duration: 60), // 10:30–11:30
        make('c', minutes: 700, duration: 30), // 11:40–12:10
      ]);
      expect(conflicts, {'a', 'b'});
    });

    test('встык не считается пересечением', () {
      expect(
        findConflicts([
          make('a', minutes: 600, duration: 60),
          make('b', minutes: 660, duration: 30),
        ]),
        isEmpty,
      );
    });

    test('без длительности — момент, конфликта нет', () {
      expect(
        findConflicts([
          make('a', minutes: 600),
          make('b', minutes: 600, duration: 60),
        ]),
        isEmpty,
      );
    });

    test('один отрезок целиком внутри другого', () {
      expect(
        findConflicts([
          make('big', minutes: 540, duration: 180),
          make('small', minutes: 600, duration: 15),
        ]),
        {'big', 'small'},
      );
    });
  });
}
