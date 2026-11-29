import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/domain/weekly_review.dart';

import '../helpers/fake_analytics_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  // 2026-11-25 — среда.
  final today = LocalDate.parse('2026-11-25');

  Future<void> openAnalytics(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('пустое состояние ведёт к выбору показателей, переключатель включает показатель',
      (tester) async {
    final analytics = FakeAnalyticsRepository();
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    expect(find.text('Choose what you want to track'), findsOneWidget);

    await tester.tap(find.text('Choose indicators'));
    await tester.pumpAndSettle();
    expect(find.text('Mood'), findsOneWidget);
    expect(find.text('Sleep'), findsOneWidget);

    await tapKey(tester, 'tracker_switch_builtin_mood');
    expect(analytics.byKey('mood').isActive, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Choose what you want to track'), findsNothing);
    expect(find.byKey(const Key('analytics_card_builtin_mood')), findsOneWidget);
    expect(find.text('Not recorded today'), findsOneWidget);
  });

  testWidgets('шкала: значение за сегодня вводится и показывается', (tester) async {
    final analytics = FakeAnalyticsRepository()..activate('mood');
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_enter_builtin_mood');
    await tapKey(tester, 'entry_scale_4');
    await tapKey(tester, 'tracker_entry_save');

    expect(
      tester.widget<Text>(find.byKey(const Key('analytics_today_builtin_mood'))).data,
      '4',
    );
    expect(analytics.entries.single.value, 4);
    expect(analytics.entries.single.date, today);
  });

  testWidgets('число: неверное значение не сохраняется, десятичная запятая принимается',
      (tester) async {
    final analytics = FakeAnalyticsRepository()..activate('sleep');
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_enter_builtin_sleep');
    await tester.enterText(find.byKey(const Key('entry_number_field')), '30');
    await tapKey(tester, 'tracker_entry_save');
    expect(find.byKey(const Key('entry_error')), findsOneWidget);
    expect(find.textContaining('From 0 to 24'), findsOneWidget);
    expect(analytics.entries, isEmpty);

    await tester.enterText(find.byKey(const Key('entry_number_field')), '7,5');
    await tapKey(tester, 'tracker_entry_save');

    expect(analytics.entries.single.value, 7.5);
    expect(
      tester.widget<Text>(find.byKey(const Key('analytics_today_builtin_sleep'))).data,
      '7.5 h',
    );
  });

  testWidgets('длительность: часы и минуты складываются в минуты', (tester) async {
    final analytics = FakeAnalyticsRepository()..activate('study');
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_enter_builtin_study');
    await tester.enterText(find.byKey(const Key('entry_hours_field')), '1');
    await tester.enterText(find.byKey(const Key('entry_minutes_field')), '30');
    await tapKey(tester, 'tracker_entry_save');

    expect(analytics.entries.single.value, 90);
    expect(
      tester.widget<Text>(find.byKey(const Key('analytics_today_builtin_study'))).data,
      '1 h 30 min',
    );
  });

  testWidgets('подсказка из дневника: подставляет значение, сохраняет пользователь',
      (tester) async {
    final analytics = FakeAnalyticsRepository()
      ..activate('mood')
      ..suggestions = {'mood': 4, 'energy': 2};
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    // Энергия выключена — подсказки по ней нет.
    expect(find.text('From your journal: Mood 4. Add it?'), findsOneWidget);
    expect(find.textContaining('Energy'), findsNothing);
    expect(analytics.entries, isEmpty);

    await tapKey(tester, 'analytics_suggestion_builtin_mood');
    await tapKey(tester, 'tracker_entry_save');

    expect(analytics.entries.single.value, 4);
    expect(find.textContaining('From your journal'), findsNothing);
  });

  testWidgets('подсказки нет, если значение за сегодня уже записано', (tester) async {
    final analytics = FakeAnalyticsRepository()
      ..activate('mood')
      ..suggestions = {'mood': 4};
    analytics.addEntry('builtin_mood', today, 2);
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    expect(find.textContaining('From your journal'), findsNothing);
  });

  testWidgets('детали: итоги, сравнение с прошлой неделей, правка и удаление записи',
      (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final analytics = FakeAnalyticsRepository()..activate('mood');
    analytics
      ..addEntry('builtin_mood', LocalDate.parse('2026-11-23'), 2)
      ..addEntry('builtin_mood', LocalDate.parse('2026-11-24'), 4)
      ..addEntry('builtin_mood', today, 3)
      ..addEntry('builtin_mood', LocalDate.parse('2026-11-17'), 5);
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_card_builtin_mood');

    expect(find.text('Average'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('tracker_comparison'))).data,
      'The average is 2 lower than in the previous period.',
    );
    expect(find.byKey(const Key('history_2026-11-24')), findsOneWidget);
    expect(find.byKey(const Key('history_2026-11-17')), findsNothing);

    // Правка записи.
    await tapKey(tester, 'history_2026-11-24');
    await tapKey(tester, 'entry_scale_5');
    await tapKey(tester, 'tracker_entry_save');
    expect(
      analytics.entries
          .firstWhere((e) => e.date == LocalDate.parse('2026-11-24'))
          .value,
      5,
    );

    // Удаление записи.
    await tapKey(tester, 'history_2026-11-24');
    await tapKey(tester, 'tracker_entry_delete');
    expect(find.byKey(const Key('history_2026-11-24')), findsNothing);

    // Прошлая неделя.
    await tapKey(tester, 'period_previous');
    expect(find.byKey(const Key('history_2026-11-17')), findsOneWidget);
    expect(find.byKey(const Key('history_2026-11-23')), findsNothing);

    // Следующая неделя снова текущая; дальше будущее — стрелка выключена.
    await tapKey(tester, 'period_next');
    expect(find.byKey(const Key('history_2026-11-23')), findsOneWidget);
    final next = tester.widget<IconButton>(find.byKey(const Key('period_next')));
    expect(next.onPressed, isNull);
  });

  testWidgets('детали: переключение на месяц', (tester) async {
    final analytics = FakeAnalyticsRepository()..activate('mood');
    analytics.addEntry('builtin_mood', LocalDate.parse('2026-11-02'), 3);
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_card_builtin_mood');

    expect(find.byKey(const Key('history_2026-11-02')), findsNothing);

    await tapKey(tester, 'period_month');

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(const Key('history_2026-11-02')), findsOneWidget);
  });

  testWidgets('детали: запись за другой день через выбор даты', (tester) async {
    final analytics = FakeAnalyticsRepository()..activate('mood');
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_card_builtin_mood');

    await tapKey(tester, 'tracker_add_other_day');
    // Календарь открывается на сегодня; выбираем 20-е число.
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tapKey(tester, 'entry_scale_3');
    await tapKey(tester, 'tracker_entry_save');

    expect(analytics.entries.single.date, LocalDate.parse('2026-11-20'));
    expect(analytics.entries.single.value, 3);
  });

  testWidgets('да/нет: ответ записывается, в итогах — дни с «да»', (tester) async {
    final analytics = FakeAnalyticsRepository();
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_manage_button');
    await tapKey(tester, 'analytics_new_tracker');
    await tester.enterText(find.byKey(const Key('tracker_name_field')), 'Зарядка');
    await tapKey(tester, 'tracker_type_boolean');
    await tapKey(tester, 'tracker_editor_save');
    expect(find.text('Зарядка'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    final custom = analytics.trackers.last;
    await tapKey(tester, 'analytics_enter_${custom.id}');
    await tapKey(tester, 'entry_yes');
    await tapKey(tester, 'tracker_entry_save');

    expect(
      tester.widget<Text>(find.byKey(Key('analytics_today_${custom.id}'))).data,
      'Yes',
    );
    expect(find.text('Yes on 1 of 1 logged days'), findsOneWidget);
  });

  testWidgets('свой показатель: пустое название и неверная шкала не проходят',
      (tester) async {
    final analytics = FakeAnalyticsRepository();
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_manage_button');
    await tapKey(tester, 'analytics_new_tracker');

    await tapKey(tester, 'tracker_editor_save');
    expect(find.text('Enter a name.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('tracker_name_field')), 'Баллы');
    await tapKey(tester, 'tracker_type_scale');
    await tester.enterText(find.byKey(const Key('tracker_max_field')), '20');
    await tapKey(tester, 'tracker_editor_save');
    expect(find.byKey(const Key('tracker_editor_error')), findsOneWidget);
    expect(find.textContaining('whole-number limits'), findsOneWidget);
    expect(analytics.trackers.where((t) => !t.isBuiltin), isEmpty);

    await tester.enterText(find.byKey(const Key('tracker_max_field')), '10');
    await tapKey(tester, 'tracker_editor_save');
    final created = analytics.trackers.last;
    expect(created.name, 'Баллы');
    expect(created.type, TrackerType.scale);
    expect(created.maxValue, 10);
  });

  testWidgets('удаление своего показателя требует подтверждения', (tester) async {
    final analytics = FakeAnalyticsRepository();
    final id = await analytics.createTracker(
      const TrackerDraft(name: 'Чтение', type: TrackerType.number),
    );
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_manage_button');

    await tapKey(tester, 'tracker_edit_$id');
    await tapKey(tester, 'tracker_editor_delete');
    expect(find.text('Delete indicator?'), findsOneWidget);

    await tapKey(tester, 'tracker_delete_cancel');
    expect(analytics.trackers.any((t) => t.id == id), isTrue);

    await tapKey(tester, 'tracker_editor_delete');
    await tapKey(tester, 'tracker_delete_confirm');
    expect(analytics.trackers.any((t) => t.id == id), isFalse);
    expect(find.text('Чтение'), findsNothing);
  });

  testWidgets('встроенный показатель нельзя править: кнопки изменения нет',
      (tester) async {
    final analytics = FakeAnalyticsRepository();
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_manage_button');

    expect(find.byKey(const Key('tracker_edit_builtin_sleep')), findsNothing);
  });

  testWidgets('недельный обзор: показатели, дела, достижения, мысли из дневника',
      (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final analytics = FakeAnalyticsRepository()..activate('mood');
    final week = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-29'),
    );
    final mood = analytics.byKey('mood');
    analytics.reviews[week] = WeeklyReview(
      range: week,
      summaries: [
        TrackerSummary(
          tracker: mood,
          stats: const TrackerStats(
            count: 2,
            sum: 7,
            average: 3.5,
            min: 3,
            max: 4,
          ),
          days: 7,
        ),
      ],
      completedTasks: const ['Написать отчёт', 'Сдать книгу'],
      milestones: const [
        ReviewMilestone(goalTitle: 'Выучить язык', title: 'Алфавит'),
      ],
      achievements: const ['Сдал экзамен'],
      proudOf: const ['Закончил главу'],
      improve: const ['Раньше ложиться'],
    );
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);

    await tapKey(tester, 'analytics_review_button');

    expect(find.textContaining('Mood: average 3.5'), findsOneWidget);
    expect(find.text('Tasks completed: 2'), findsOneWidget);
    expect(find.textContaining('Написать отчёт'), findsOneWidget);
    expect(find.text('Goal steps completed: 1'), findsOneWidget);
    expect(find.textContaining('Алфавит — Выучить язык'), findsOneWidget);
    expect(find.textContaining('Сдал экзамен'), findsOneWidget);
    expect(find.text('What I am proud of'), findsOneWidget);
    expect(find.textContaining('Закончил главу'), findsOneWidget);
    expect(find.text('What I want to improve'), findsOneWidget);
    expect(find.textContaining('Раньше ложиться'), findsOneWidget);

    // Прошлая неделя пуста — нейтральное сообщение, без упрёков.
    await tapKey(tester, 'period_previous');
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.textContaining('Написать отчёт'), findsNothing);
  });

  testWidgets('недельный обзор: длинный список сокращается', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final analytics = FakeAnalyticsRepository();
    final week = DateRange(
      LocalDate.parse('2026-11-23'),
      LocalDate.parse('2026-11-29'),
    );
    analytics.reviews[week] = WeeklyReview(
      range: week,
      completedTasks: [for (var i = 1; i <= 8; i++) 'Задача $i'],
    );
    await pumpApp(tester, analytics: analytics, today: today);
    await openAnalytics(tester);
    await tapKey(tester, 'analytics_review_button');

    expect(find.text('Tasks completed: 8'), findsOneWidget);
    expect(find.textContaining('Задача 5'), findsOneWidget);
    expect(find.textContaining('Задача 6'), findsNothing);
    expect(find.textContaining('and 3 more'), findsOneWidget);
  });
}
