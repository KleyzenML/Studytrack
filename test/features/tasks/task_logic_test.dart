import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/recurrence.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/task_query.dart';

Task make(
  String id, {
  LocalDate? due,
  int? minutes,
  TaskPriority priority = TaskPriority.medium,
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
  String? categoryId,
  int created = 0,
}) {
  final time = DateTime.utc(2026, 11, 1, 12, created);
  return Task(
    id: id,
    title: id,
    description: '',
    dueDate: due,
    dueMinutes: minutes,
    plannedDurationMin: null,
    priority: priority,
    status: status,
    categoryId: categoryId,
    recurrence: null,
    completedAt: completedAt,
    createdAt: time,
    updatedAt: time,
  );
}

void main() {
  final today = LocalDate(2026, 11, 18);

  group('sectionizeTasks', () {
    test('раскладывает по секциям', () {
      final sections = sectionizeTasks(
        [
          make('old', due: LocalDate(2026, 11, 10)),
          make('now', due: today),
          make('later', due: LocalDate(2026, 11, 30)),
          make('free'),
          make(
            'doneToday',
            status: TaskStatus.done,
            completedAt: DateTime.utc(2026, 11, 18, 5),
          ),
          make(
            'doneBefore',
            status: TaskStatus.done,
            completedAt: DateTime.utc(2026, 11, 10, 5),
          ),
          make('cancelled', status: TaskStatus.cancelled),
        ],
        today,
        localDateOf: (m) => LocalDate(m.year, m.month, m.day),
      );

      expect(sections.overdue.map((t) => t.id), ['old']);
      expect(sections.today.map((t) => t.id), ['now']);
      expect(sections.upcoming.map((t) => t.id), ['later']);
      expect(sections.noDate.map((t) => t.id), ['free']);
      expect(sections.doneToday.map((t) => t.id), ['doneToday']);
    });

    test('внутри дня: время, затем важность, затем старшинство', () {
      final sections = sectionizeTasks(
        [
          make('noTime', due: today),
          make('late', due: today, minutes: 18 * 60),
          make('early', due: today, minutes: 8 * 60),
          make('lowNoTime', due: today, priority: TaskPriority.low, created: 5),
          make('highNoTime', due: today, priority: TaskPriority.high, created: 9),
        ],
        today,
      );
      expect(
        sections.today.map((t) => t.id),
        ['early', 'late', 'highNoTime', 'noTime', 'lowNoTime'],
      );
    });

    test('hasActive', () {
      expect(sectionizeTasks(const [], today).hasActive, isFalse);
      expect(sectionizeTasks([make('a')], today).hasActive, isTrue);
    });
  });

  test('filterTasksByCategory', () {
    final tasks = [make('a', categoryId: 'x'), make('b'), make('c', categoryId: 'x')];
    expect(filterTasksByCategory(tasks, null), hasLength(3));
    expect(filterTasksByCategory(tasks, 'x').map((t) => t.id), ['a', 'c']);
  });

  group('TaskDraft.problem', () {
    test('пустое название', () {
      expect(const TaskDraft(title: '  ').problem, TaskDraftProblem.noTitle);
    });

    test('время без даты', () {
      expect(
        const TaskDraft(title: 'x', dueMinutes: 600).problem,
        TaskDraftProblem.timeWithoutDate,
      );
    });

    test('повтор без даты и без дней', () {
      expect(
        const TaskDraft(
          title: 'x',
          recurrence: Recurrence(type: RecurrenceType.daily),
        ).problem,
        TaskDraftProblem.repeatWithoutDate,
      );
      expect(
        TaskDraft(
          title: 'x',
          dueDate: today,
          recurrence: const Recurrence(type: RecurrenceType.weekdays),
        ).problem,
        TaskDraftProblem.repeatWithoutDays,
      );
    });

    test('нормальный черновик', () {
      expect(TaskDraft(title: 'x', dueDate: today, dueMinutes: 600).problem, isNull);
    });

    test('равенство учитывает подзадачи', () {
      const a = TaskDraft(title: 'x', subtasks: [SubtaskDraft(title: 's')]);
      const b = TaskDraft(title: 'x', subtasks: [SubtaskDraft(title: 's')]);
      const c = TaskDraft(title: 'x', subtasks: [SubtaskDraft(title: 't')]);
      expect(a, b);
      expect(a == c, isFalse);
    });
  });
}
