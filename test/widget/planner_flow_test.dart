import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

// ignore: always_use_package_imports
import '../helpers/fake_tasks_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18); // среда

Task sample(
  String id,
  String title, {
  LocalDate? due,
  int? minutes,
  int? duration,
  TaskStatus status = TaskStatus.todo,
}) {
  final time = DateTime.utc(2026, 11, 10, 12);
  return Task(
    id: id,
    title: title,
    description: '',
    dueDate: due,
    dueMinutes: minutes,
    plannedDurationMin: duration,
    priority: TaskPriority.medium,
    status: status,
    categoryId: null,
    recurrence: null,
    completedAt: status == TaskStatus.done ? DateTime.utc(2026, 11, 18, 6) : null,
    createdAt: time,
    updatedAt: time,
  );
}

Future<void> openPlanner(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text('Tasks')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open_planner_button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('открывается на месяце текущего дня', (tester) async {
    await pumpApp(tester, today: _today);
    await openPlanner(tester);

    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(const Key('day_2026-11-18')), findsOneWidget);
    expect(find.text('Nothing planned for this day.'), findsOneWidget);
  });

  testWidgets('листание месяцев и возврат на «Сегодня»', (tester) async {
    await pumpApp(tester, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byKey(const Key('planner_next')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);

    await tester.tap(find.byKey(const Key('planner_prev')));
    await tester.tap(find.byKey(const Key('planner_prev')));
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);

    await tester.tap(find.byKey(const Key('planner_today_button')));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('выбор дня показывает его план', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Лекция', due: LocalDate(2026, 11, 20), minutes: 9 * 60),
        sample('2', 'Сегодняшняя', due: _today),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    expect(find.text('Сегодняшняя'), findsOneWidget);
    expect(find.text('Лекция'), findsNothing);

    await tester.tap(find.byKey(const Key('day_2026-11-20')));
    await tester.pumpAndSettle();

    expect(find.text('Лекция'), findsOneWidget);
    expect(find.text('Сегодняшняя'), findsNothing);
  });

  testWidgets('в плане: по времени, в течение дня и выполненные',
      (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Утренняя', due: _today, minutes: 8 * 60),
        sample('2', 'Без времени', due: _today),
        sample('3', 'Сделанная', due: _today, status: TaskStatus.done),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Any time'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Утренняя'), findsOneWidget);
    expect(find.text('Без времени'), findsOneWidget);
    expect(find.text('Сделанная'), findsOneWidget);
  });

  testWidgets('режимы «Неделя» и «День»', (tester) async {
    await pumpApp(tester, today: _today);
    await openPlanner(tester);

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    // В английской локали неделя начинается с воскресенья: 15–21 ноября.
    expect(find.byKey(const Key('day_2026-11-15')), findsOneWidget);
    expect(find.byKey(const Key('day_2026-11-21')), findsOneWidget);
    expect(find.byKey(const Key('day_2026-11-22')), findsNothing);

    await tester.tap(find.byKey(const Key('planner_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('day_2026-11-22')), findsOneWidget);
    expect(find.byKey(const Key('day_2026-11-21')), findsNothing);

    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('day_2026-11-22')), findsNothing);
  });

  testWidgets('отметка выполненной из плана', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Сделать', due: _today)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byKey(const Key('plan_toggle_1')));
    await tester.pumpAndSettle();

    expect(tasks.visibleTasks.single.isDone, isTrue);
  });

  testWidgets('длительность выбирается в окне, время сохраняется',
      (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Лекция', due: _today, minutes: 10 * 60)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byKey(const Key('plan_time_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan_duration_90')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan_save_slot')));
    await tester.pumpAndSettle();

    final task = tasks.visibleTasks.single;
    expect(task.plannedDurationMin, 90);
    expect(task.dueMinutes, 10 * 60);
  });

  testWidgets('«Убрать время» снимает время и длительность', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Лекция', due: _today, minutes: 600, duration: 60)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byKey(const Key('plan_time_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan_clear_time')));
    await tester.pumpAndSettle();

    final task = tasks.visibleTasks.single;
    expect(task.dueMinutes, isNull);
    expect(task.plannedDurationMin, isNull);
    expect(find.text('Any time'), findsOneWidget);
  });

  testWidgets('пересекающиеся задачи помечены', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Первая', due: _today, minutes: 600, duration: 60),
        sample('2', 'Вторая', due: _today, minutes: 630, duration: 60),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    expect(find.text('Overlaps with another task'), findsNWidgets(2));
  });

  testWidgets('новая задача из планировщика сразу на выбранный день',
      (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byKey(const Key('day_2026-11-20')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('task_title_field')), 'Сдать курсовую');
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    expect(tasks.visibleTasks.single.dueDate, LocalDate(2026, 11, 20));
    expect(find.text('Сдать курсовую'), findsOneWidget);
  });

  testWidgets('нетронутая новая задача закрывается без вопроса', (tester) async {
    await pumpApp(tester, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Planner'), findsOneWidget);
  });

  testWidgets('длительность задаётся в редакторе задачи', (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task_title_field')), 'Семинар');
    await tester.ensureVisible(find.byKey(const Key('task_duration_45')));
    await tester.tap(find.byKey(const Key('task_duration_45')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    expect(tasks.visibleTasks.single.plannedDurationMin, 45);
  });

  testWidgets('крупный шрифт: календарь не переполняется', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final tasks = FakeTasksRepository(
      tasks: [for (var i = 0; i < 5; i++) sample('$i', 'Задача $i', due: _today)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openPlanner(tester);

    expect(tester.takeException(), isNull);
  });
}
