import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

// ignore: always_use_package_imports
import '../helpers/fake_tasks_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18);

Task sample(
  String id,
  String title, {
  LocalDate? due,
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
  String? categoryId,
}) {
  final time = DateTime.utc(2026, 11, 10, 12);
  return Task(
    id: id,
    title: title,
    description: '',
    dueDate: due,
    dueMinutes: null,
    plannedDurationMin: null,
    priority: TaskPriority.medium,
    status: status,
    categoryId: categoryId,
    recurrence: null,
    completedAt: completedAt,
    createdAt: time,
    updatedAt: time,
  );
}

Future<void> openTasksTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Tasks'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('пустой список приглашает создать задачу', (tester) async {
    await pumpApp(tester, today: _today);
    await openTasksTab(tester);

    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('New task'), findsWidgets);
  });

  testWidgets('создание: название и дата «Сегодня» попадают в список',
      (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task_title_field')),
      'Купить молоко',
    );
    await tester.tap(find.byKey(const Key('task_date_today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    expect(tasks.saveCalls, 1);
    expect(tasks.visibleTasks.single.title, 'Купить молоко');
    expect(tasks.visibleTasks.single.dueDate, _today);
    expect(find.text('Купить молоко'), findsOneWidget);
    expect(find.text('Today'), findsWidgets); // заголовок секции
  });

  testWidgets('сохранить без названия нельзя', (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    expect(tasks.saveCalls, 0);
    expect(find.text('Add a title first'), findsOneWidget);
  });

  testWidgets('секции: ранее, сегодня, впереди, без даты', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Старая', due: LocalDate(2026, 11, 1)),
        sample('2', 'Сегодняшняя', due: _today),
        sample('3', 'Будущая', due: LocalDate(2026, 12, 1)),
        sample('4', 'Без срока'),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    for (final text in [
      'Earlier',
      'Upcoming',
      'No date',
      'Старая',
      'Сегодняшняя',
      'Будущая',
      'Без срока',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });

  testWidgets('отметка выполненной переносит в «Сделано», Undo возвращает',
      (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Позвонить', due: _today)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.byKey(const Key('task_toggle_1')));
    await tester.pumpAndSettle();

    expect(tasks.visibleTasks.single.isDone, isTrue);
    expect(find.text('Task completed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(tasks.visibleTasks.single.isTodo, isTrue);
  });

  testWidgets('смахивание удаляет, Undo восстанавливает', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Лишняя', due: _today)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.text('Лишняя'), findsNothing);
    expect(tasks.visibleTasks, isEmpty);
    expect(find.text('Task deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Лишняя'), findsOneWidget);
  });

  testWidgets('«На сегодня» переносит просроченные', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [sample('1', 'Старая', due: LocalDate(2026, 11, 1))],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.text('Move to today'));
    await tester.pumpAndSettle();

    expect(tasks.visibleTasks.single.dueDate, _today);
    expect(find.text('Earlier'), findsNothing);
  });

  testWidgets('вкладки «Сделано» и «Отменены»', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Готовая',
            status: TaskStatus.done, completedAt: DateTime.utc(2026, 11, 5)),
        sample('2', 'Брошенная', status: TaskStatus.cancelled),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    expect(find.text('Готовая'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Готовая'), findsOneWidget);
    expect(find.text('Брошенная'), findsNothing);

    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Брошенная'), findsOneWidget);
  });

  testWidgets('выход из изменённого редактора спрашивает подтверждение',
      (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task_title_field')), 'Черновик');
    await tester.pump(); // экран должен перестроиться и узнать о правке
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(tasks.saveCalls, 0);
    expect(find.byKey(const Key('task_title_field')), findsNothing);
  });

  testWidgets('подзадача добавляется и сохраняется', (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task_title_field')), 'Поход');
    await tester.ensureVisible(find.byKey(const Key('task_add_subtask')));
    await tester.tap(find.byKey(const Key('task_add_subtask')));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Subtask'), 'Палатка');
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    final saved = tasks.visibleTasks.single;
    expect(saved.subtasks.single.title, 'Палатка');
    expect(find.text('0/1'), findsOneWidget);
  });

  testWidgets('крупный шрифт: список не переполняется', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        sample('1', 'Очень длинное название задачи, которое не помещается в одну строку экрана',
            due: _today),
      ],
    );
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester, tasks: tasks, today: _today);
    await openTasksTab(tester);

    expect(tester.takeException(), isNull);
  });
}
