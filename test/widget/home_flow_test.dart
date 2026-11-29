import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

import '../helpers/fake_analytics_repository.dart';
import '../helpers/fake_goals_repository.dart';
import '../helpers/fake_notes_repository.dart';
import '../helpers/fake_reminders_repository.dart';
import '../helpers/fake_tasks_repository.dart';
import '../helpers/pump_app.dart';

// 2026-11-15 — воскресенье. Фейковые часы задач стоят на этой же дате.
final _today = LocalDate(2026, 11, 15);
final _created = DateTime.utc(2026, 11, 1);

Task task(
  String id,
  String title, {
  LocalDate? due,
  int? minutes,
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
}) {
  return Task(
    id: id,
    title: title,
    description: '',
    dueDate: due,
    dueMinutes: minutes,
    plannedDurationMin: null,
    priority: TaskPriority.medium,
    status: status,
    categoryId: null,
    recurrence: null,
    completedAt: completedAt,
    createdAt: _created,
    updatedAt: _created,
  );
}

Goal goal(String id, String title, {int? manual, LocalDate? deadline}) {
  return Goal(
    id: id,
    title: title,
    description: '',
    horizon: GoalHorizon.short,
    deadline: deadline,
    status: GoalStatus.active,
    manualProgress: manual,
    milestones: const [],
    linkedTasks: const [],
    createdAt: _created,
    updatedAt: _created,
  );
}

Note note(String id) => Note(
      id: id,
      title: 'Заметка',
      content: '',
      categoryId: null,
      isPinned: false,
      tags: const [],
      createdAt: _created,
      updatedAt: _created,
    );

void main() {
  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('новый пользователь видит «С чего начнём?» с тремя действиями',
      (tester) async {
    tall(tester);
    await pumpApp(tester, today: _today);

    expect(find.byKey(const Key('home_onboarding')), findsOneWidget);
    expect(find.text('Add a task'), findsOneWidget);
    expect(find.text('Write in the journal'), findsOneWidget);
    expect(find.text('Set a goal'), findsOneWidget);
    // Панели с блоками и быстрыми действиями нет.
    expect(find.byKey(const Key('home_today')), findsNothing);
    expect(find.byKey(const Key('home_quick_task')), findsNothing);
  });

  testWidgets('действие онбординга открывает нужный экран', (tester) async {
    tall(tester);
    await pumpApp(tester, today: _today);

    await tester.tap(find.byKey(const Key('home_onboard_goal')), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_onboarding')), findsNothing);
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('приветствие: время суток, имя и дата', (tester) async {
    tall(tester);
    await pumpApp(
      tester,
      today: _today,
      now: DateTime(2026, 11, 15, 9),
      initial: const AppPreferences(
        themeMode: AppThemeMode.light,
        language: AppLanguage.en,
        userName: 'Anna',
      ),
    );

    expect(
      tester.widget<Text>(find.byKey(const Key('home_greeting'))).data,
      'Good morning, Anna',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('home_date'))).data,
      'Sunday, November 15, 2026',
    );
  });

  testWidgets('без имени — просто приветствие; вечером — «добрый вечер»',
      (tester) async {
    tall(tester);
    await pumpApp(tester, today: _today, now: DateTime(2026, 11, 15, 19));

    expect(
      tester.widget<Text>(find.byKey(const Key('home_greeting'))).data,
      'Good evening',
    );
  });

  testWidgets('«Сегодня»: пять задач, остальные — «ещё N», счётчик', (tester) async {
    tall(tester);
    final tasks = FakeTasksRepository(
      tasks: [
        for (var i = 1; i <= 7; i++)
          task('t$i', 'Дело $i', due: _today, minutes: 8 * 60 + i),
        task(
          'done',
          'Сделано',
          due: _today,
          status: TaskStatus.done,
          completedAt: DateTime(2026, 11, 15, 8),
        ),
        task('tomorrow', 'Завтра', due: _today.addDays(1)),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);

    for (var i = 1; i <= 5; i++) {
      expect(find.text('Дело $i'), findsOneWidget);
    }
    expect(find.text('Дело 6'), findsNothing);
    expect(find.text('Завтра'), findsNothing);
    expect(find.text('Сделано'), findsNothing);
    expect(find.text('+ 2 more'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('home_today_count'))).data, '1 of 8');
  });

  testWidgets('задачу можно отметить выполненной прямо с главной', (tester) async {
    tall(tester);
    final tasks = FakeTasksRepository(
      tasks: [task('a', 'Позвонить', due: _today), task('b', 'Купить', due: _today)],
    );
    await pumpApp(tester, tasks: tasks, today: _today);
    expect(tester.widget<Text>(find.byKey(const Key('home_today_count'))).data, '0 of 2');

    await tester.tap(find.byKey(const Key('home_task_check_a')));
    await tester.pumpAndSettle();

    expect(find.text('Позвонить'), findsNothing);
    expect(find.text('Купить'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('home_today_count'))).data, '1 of 2');
    expect(
      (await tasks.getTask('a'))!.status,
      TaskStatus.done,
    );
  });

  testWidgets('все задачи на сегодня сделаны — спокойное сообщение', (tester) async {
    tall(tester);
    final tasks = FakeTasksRepository(
      tasks: [
        task('a', 'Сделано', due: _today, status: TaskStatus.done, completedAt: DateTime(2026, 11, 15, 8)),
      ],
    );
    await pumpApp(tester, tasks: tasks, today: _today);

    expect(find.text('Everything planned for today is done.'), findsOneWidget);
    expect(find.byKey(const Key('home_add_task')), findsNothing);
  });

  testWidgets('на сегодня пусто — приглашение добавить задачу', (tester) async {
    tall(tester);
    final goals = FakeGoalsRepository(goals: [goal('g', 'Выучить язык', manual: 10)]);
    await pumpApp(tester, goals: goals, today: _today);

    expect(find.byKey(const Key('home_onboarding')), findsNothing);
    expect(find.text('Nothing planned for today.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_add_task')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home_today')), findsNothing);
  });

  testWidgets('ближайшее напоминание показывается, пропущенные — нет', (tester) async {
    tall(tester);
    final reminders = FakeRemindersRepository(
      reminders: [
        Reminder(
          id: 'soon',
          title: 'Встреча',
          remindAt: WallTime.parse('2026-11-15T14:30'),
          repeat: null,
          isEnabled: true,
          notificationId: 1,
        ),
        Reminder(
          id: 'past',
          title: 'Давнее',
          remindAt: WallTime.parse('2026-11-15T07:00'),
          repeat: null,
          isEnabled: true,
          notificationId: 2,
        ),
      ],
    );
    await pumpApp(
      tester,
      reminders: reminders,
      today: _today,
      now: DateTime(2026, 11, 15, 9),
    );

    expect(find.text('Next reminder'), findsOneWidget);
    expect(find.text('Встреча'), findsOneWidget);
    expect(find.text('Давнее'), findsNothing);
  });

  testWidgets('нет напоминаний — блока нет', (tester) async {
    tall(tester);
    final notes = FakeNotesRepository(notes: [note('n')]);
    await pumpApp(tester, notes: notes, today: _today);

    expect(find.byKey(const Key('home_reminder')), findsNothing);
    expect(find.byKey(const Key('home_goals')), findsNothing);
    expect(find.byKey(const Key('home_achievement')), findsNothing);
    expect(find.byKey(const Key('home_state')), findsNothing);
    // Быстрые действия есть всегда, когда пользователь не новый.
    expect(find.byKey(const Key('home_quick_note')), findsOneWidget);
  });

  testWidgets('быстрые действия открывают нужные экраны', (tester) async {
    tall(tester);
    final notes = FakeNotesRepository(notes: [note('n')]);
    await pumpApp(tester, notes: notes, today: _today);

    await tester.tap(find.byKey(const Key('home_quick_tracker')));
    await tester.pumpAndSettle();
    expect(find.text('Choose what you want to track'), findsOneWidget);
  });

  testWidgets('настроение и энергия: оценка записывается и выделяется',
      (tester) async {
    tall(tester);
    final analytics = FakeAnalyticsRepository()
      ..activate('mood')
      ..activate('energy');
    await pumpApp(tester, analytics: analytics, today: _today);

    expect(find.text('How are you today?'), findsOneWidget);
    expect(find.text('Mood'), findsOneWidget);
    expect(find.text('Energy'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_scale_mood_4')));
    await tester.pumpAndSettle();

    final entry = analytics.entries.single;
    expect(entry.trackerId, 'builtin_mood');
    expect(entry.value, 4);
    expect(entry.date, _today);
    final chip = tester.widget<ChoiceChip>(find.byKey(const Key('home_scale_mood_4')));
    expect(chip.selected, isTrue);

    // Повторная отметка заменяет прежнюю.
    await tester.tap(find.byKey(const Key('home_scale_mood_2')));
    await tester.pumpAndSettle();
    expect(analytics.entries.single.value, 2);
  });

  testWidgets('цели: до трёх, с процентами', (tester) async {
    tall(tester);
    final goals = FakeGoalsRepository(
      goals: [
        goal('a', 'Сдать экзамен', manual: 60, deadline: _today.addDays(10)),
        goal('b', 'Курс', manual: 30, deadline: _today.addDays(20)),
        goal('c', 'Бег', manual: 5, deadline: _today.addDays(30)),
        goal('d', 'Четвёртая', manual: 1, deadline: _today.addDays(40)),
      ],
    );
    await pumpApp(tester, goals: goals, today: _today);

    expect(find.text('My goals'), findsOneWidget);
    expect(find.text('Сдать экзамен'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('Бег'), findsOneWidget);
    expect(find.text('Четвёртая'), findsNothing);
  });

  testWidgets('последнее достижение показывается', (tester) async {
    tall(tester);
    final achievements = FakeAchievementsRepository(
      items: [
        Achievement(
          id: 'a1',
          title: 'Закончил главу',
          description: '',
          achievedOn: _today.addDays(-2),
          note: '',
          goalId: null,
          createdAt: _created,
        ),
      ],
    );
    await pumpApp(tester, achievements: achievements, today: _today);

    expect(find.text('Recent achievement'), findsOneWidget);
    expect(find.text('Закончил главу'), findsOneWidget);
  });

  testWidgets('имя из настроек появляется в приветствии', (tester) async {
    tall(tester);
    final settings = await pumpApp(tester, today: _today, now: DateTime(2026, 11, 15, 9));

    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('settings_name_field')), 'Bob');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(settings.saved.userName, 'Bob');
    expect(
      tester.widget<Text>(find.byKey(const Key('home_greeting'))).data,
      'Good morning, Bob',
    );
  });
}
