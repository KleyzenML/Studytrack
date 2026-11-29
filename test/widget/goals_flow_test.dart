import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

// ignore: always_use_package_imports
import '../helpers/fake_goals_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18);
final _created = DateTime.utc(2026, 11, 1);

Goal sampleGoal(
  String id, {
  String? title,
  List<Milestone> milestones = const [],
  GoalStatus status = GoalStatus.active,
  LocalDate? deadline,
  GoalHorizon horizon = GoalHorizon.short,
  int? manual,
}) {
  return Goal(
    id: id,
    title: title ?? 'Цель $id',
    description: '',
    horizon: horizon,
    deadline: deadline,
    status: status,
    manualProgress: manual,
    milestones: milestones,
    linkedTasks: const [],
    createdAt: _created,
    updatedAt: _created,
  );
}

/// Высокий экран: редактор цели длинный, а список строит только видимое.
void tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> openGoals(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Goals'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('пустая вкладка предлагает добавить цель', (tester) async {
    tallScreen(tester);
    await pumpApp(tester, today: _today);
    await openGoals(tester);
    expect(find.text('No goals yet'), findsOneWidget);
  });

  testWidgets('создаёт цель с этапами и считает прогресс', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository();
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);

    await tester.tap(find.byKey(const Key('goals_add_button')));
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('goal_save_button'));
    expect(tester.widget<TextButton>(save).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('goal_title_field')), 'Сдать сессию');
    await tester.pump();
    await tester.tap(find.byKey(const Key('goal_horizon_mid')));
    await tester.pump();

    for (final name in ['Математика', 'Физика']) {
      await tester.enterText(find.byKey(const Key('goal_milestone_input')), name);
      await tester.tap(find.byKey(const Key('goal_milestone_add')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('goal_milestone_check_0')));
    await tester.pump();

    // Один этап из двух.
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = goals.visibleGoals.single;
    expect(saved.title, 'Сдать сессию');
    expect(saved.horizon, GoalHorizon.mid);
    expect(saved.milestones.map((m) => m.title), ['Математика', 'Физика']);
    expect(saved.milestones.first.isDone, isTrue);

    expect(find.text('Mid-term goals'), findsOneWidget);
    expect(find.byKey(Key('goal_progress_${saved.id}')), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Steps: 1/2'), findsOneWidget);
  });

  testWidgets('без этапов прогресс задаётся ползунком', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository();
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);
    await tester.tap(find.byKey(const Key('goals_add_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('goal_title_field')), 'Бегать');
    await tester.pump();
    expect(find.byKey(const Key('goal_manual_slider')), findsOneWidget);

    final slider = tester.getRect(find.byKey(const Key('goal_manual_slider')));
    await tester.tapAt(Offset(slider.center.dx, slider.center.dy));
    await tester.pump();
    expect(goals.visibleGoals, isEmpty);

    // После добавления этапа ползунок исчезает: прогресс считается по этапам.
    await tester.enterText(find.byKey(const Key('goal_milestone_input')), 'Первый шаг');
    await tester.tap(find.byKey(const Key('goal_milestone_add')));
    await tester.pump();
    expect(find.byKey(const Key('goal_manual_slider')), findsNothing);
    expect(find.text('0%'), findsWidgets);
  });

  testWidgets('фильтры по статусу', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(
      goals: [
        sampleGoal('a', title: 'Активная'),
        sampleGoal('b', title: 'На паузе', status: GoalStatus.paused),
        sampleGoal('c', title: 'Готовая', status: GoalStatus.achieved),
      ],
    );
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);

    expect(find.text('Активная'), findsOneWidget);
    expect(find.text('На паузе'), findsNothing);

    await tester.tap(find.byKey(const Key('goal_filter_paused')));
    await tester.pumpAndSettle();
    expect(find.text('На паузе'), findsOneWidget);
    expect(find.text('Активная'), findsNothing);

    await tester.tap(find.byKey(const Key('goal_filter_all')));
    await tester.pumpAndSettle();
    expect(find.text('Активная'), findsOneWidget);
    expect(find.text('Готовая'), findsOneWidget);
  });

  testWidgets('просроченный срок помечается', (tester) async {
    tallScreen(tester);
    await pumpApp(
      tester,
      goals: FakeGoalsRepository(
        goals: [sampleGoal('a', deadline: LocalDate(2026, 11, 1))],
      ),
      today: _today,
    );
    await openGoals(tester);
    expect(find.textContaining('Overdue'), findsOneWidget);
  });

  testWidgets('цель, ставшая достигнутой, предлагает создать достижение', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(goals: [sampleGoal('a', title: 'Диплом')]);
    final achievements = FakeAchievementsRepository();
    await pumpApp(
      tester,
      goals: goals,
      achievements: achievements,
      today: _today,
    );
    await openGoals(tester);

    await tester.tap(find.byKey(const Key('goal_item_a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goal_status_achieved')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('goal_save_button')));
    await tester.pumpAndSettle();

    expect(goals.visibleGoals.single.status, GoalStatus.achieved);
    expect(find.text('Goal achieved! Add it to achievements?'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final created = achievements.visibleItems.single;
    expect(created.title, 'Диплом');
    expect(created.goalId, 'a');
    expect(created.achievedOn, _today);
  });

  testWidgets('удаление цели с отменой', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(goals: [sampleGoal('a', title: 'Удалить')]);
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);
    await tester.tap(find.byKey(const Key('goal_item_a')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('goal_delete_button')));
    await tester.pumpAndSettle();
    expect(goals.visibleGoals, isEmpty);
    expect(find.text('Goal deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(goals.visibleGoals.length, 1);
  });

  testWidgets('привязка задач: выбор и отвязка, прогресс не меняется', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(
      goals: [
        sampleGoal(
          'a',
          title: 'Цель',
          milestones: const [
            Milestone(id: 'm1', title: 'x', isDone: false),
          ],
        ),
      ],
      linkableTasks: const [
        LinkedTask(id: 't1', title: 'Купить книгу', isDone: false),
        LinkedTask(id: 't2', title: 'Записаться', isDone: false),
      ],
    );
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);
    await tester.tap(find.byKey(const Key('goal_item_a')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('goal_link_tasks')));
    await tester.tap(find.byKey(const Key('goal_link_tasks')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('link_task_t1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('link_tasks_done')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('goal_linked_t1')), findsOneWidget);
    expect(find.byKey(const Key('goal_linked_t2')), findsNothing);
    expect(find.text('0%'), findsWidgets); // привязка прогресс не двигает

    await tester.tap(find.byKey(const Key('goal_save_button')));
    await tester.pumpAndSettle();
    expect(goals.linkedIds['a'], ['t1']);
  });

  testWidgets('выход с несохранёнными изменениями спрашивает подтверждение', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(goals: [sampleGoal('a', title: 'Цель')]);
    await pumpApp(tester, goals: goals, today: _today);
    await openGoals(tester);
    await tester.tap(find.byKey(const Key('goal_item_a')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('goal_title_field')), 'Цель 2');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(goals.visibleGoals.single.title, 'Цель');
  });

  testWidgets('достижения: создание и лента вместе с выполненными этапами', (tester) async {
    tallScreen(tester);
    final goals = FakeGoalsRepository(
      goals: [
        sampleGoal(
          'a',
          title: 'Английский',
          milestones: [
            Milestone(
              id: 'm1',
              title: 'Уровень A2',
              isDone: true,
              doneAt: DateTime(2026, 11, 10, 12).toUtc(),
            ),
          ],
        ),
      ],
    );
    final achievements = FakeAchievementsRepository();
    await pumpApp(
      tester,
      goals: goals,
      achievements: achievements,
      today: _today,
    );
    await openGoals(tester);

    await tester.tap(find.byKey(const Key('goals_tab_achievements')));
    await tester.pumpAndSettle();
    expect(find.text('What I have already done'), findsOneWidget);
    expect(find.text('Step done: Уровень A2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('goals_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('achievement_title_field')),
      'Пробежал 5 км',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('achievement_save_button')));
    await tester.pumpAndSettle();

    expect(achievements.visibleItems.single.title, 'Пробежал 5 км');
    expect(achievements.visibleItems.single.achievedOn, _today);
    expect(find.text('Пробежал 5 км'), findsOneWidget);
    expect(find.text('Step done: Уровень A2'), findsOneWidget);
  });

  testWidgets('достижение редактируется и удаляется', (tester) async {
    tallScreen(tester);
    final achievements = FakeAchievementsRepository(
      items: [
        Achievement(
          id: 'x',
          title: 'Старое',
          description: '',
          achievedOn: LocalDate(2026, 11, 5),
          note: '',
          goalId: null,
          createdAt: _created,
        ),
      ],
    );
    await pumpApp(tester, achievements: achievements, today: _today);
    await openGoals(tester);
    await tester.tap(find.byKey(const Key('goals_tab_achievements')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('achievement_item_x')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('achievement_title_field')), 'Новое имя');
    await tester.pump();
    await tester.tap(find.byKey(const Key('achievement_save_button')));
    await tester.pumpAndSettle();
    expect(achievements.visibleItems.single.title, 'Новое имя');

    await tester.tap(find.byKey(const Key('achievement_item_x')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('achievement_delete_button')));
    await tester.pumpAndSettle();
    expect(achievements.visibleItems, isEmpty);
    expect(find.text('Achievement deleted'), findsOneWidget);
  });
}
