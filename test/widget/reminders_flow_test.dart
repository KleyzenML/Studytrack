import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';

// ignore: always_use_package_imports
import '../helpers/fake_notification_scheduler.dart';
// ignore: always_use_package_imports
import '../helpers/fake_reminders_repository.dart';
// ignore: always_use_package_imports
import '../helpers/fake_tasks_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18);

Future<void> openReminders(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Tasks'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open_reminders_button')));
  await tester.pumpAndSettle();
}

Reminder sample(String id, String title, {bool enabled = true}) {
  // Через год: всегда «в будущем», сколько бы ни было на часах.
  final future = DateTime.now().add(const Duration(days: 365));
  return Reminder(
    id: id,
    title: title,
    remindAt: WallTime.fromDateTime(future),
    repeat: null,
    isEnabled: enabled,
    notificationId: 1,
  );
}

void main() {
  testWidgets('пустой экран напоминаний', (tester) async {
    await pumpApp(tester, today: _today);
    await openReminders(tester);

    expect(find.text('No reminders yet'), findsOneWidget);
  });

  testWidgets('создание напоминания: сохраняется и появляется в списке',
      (tester) async {
    final reminders = FakeRemindersRepository();
    await pumpApp(tester, reminders: reminders, today: _today);
    await openReminders(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reminder_title_field')),
      'Выпить воды',
    );
    await tester.tap(find.byKey(const Key('reminder_save_button')));
    await tester.pumpAndSettle();

    expect(reminders.saveCalls, 1);
    expect(reminders.items.single.title, 'Выпить воды');
    expect(find.text('Выпить воды'), findsOneWidget);
  });

  testWidgets('без названия не сохраняется', (tester) async {
    final reminders = FakeRemindersRepository();
    await pumpApp(tester, reminders: reminders, today: _today);
    await openReminders(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reminder_save_button')));
    await tester.pumpAndSettle();

    expect(reminders.saveCalls, 0);
    expect(find.text('Say what to remind about'), findsOneWidget);
  });

  testWidgets('создание просит разрешение, если его нет', (tester) async {
    final scheduler = FakeNotificationScheduler(notificationsAllowed: false);
    await pumpApp(tester, scheduler: scheduler, today: _today);
    await openReminders(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reminder_title_field')), 'x');
    await tester.tap(find.byKey(const Key('reminder_save_button')));
    await tester.pumpAndSettle();

    expect(scheduler.permissionRequests, 1);
  });

  testWidgets('выключатель отключает напоминание', (tester) async {
    final reminders = FakeRemindersRepository(reminders: [sample('a', 'Звонок')]);
    await pumpApp(tester, reminders: reminders, today: _today);
    await openReminders(tester);

    await tester.tap(find.byKey(const Key('reminder_switch_a')));
    await tester.pumpAndSettle();

    expect(reminders.items.single.isEnabled, isFalse);
    expect(find.text('Off or finished'), findsOneWidget);
  });

  testWidgets('карточка про выключенные уведомления и кнопка «Разрешить»',
      (tester) async {
    final scheduler = FakeNotificationScheduler(notificationsAllowed: false);
    await pumpApp(tester, scheduler: scheduler, today: _today);
    await openReminders(tester);

    expect(find.byKey(const Key('perm_notifications')), findsOneWidget);

    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();

    expect(scheduler.permissionRequests, 1);
    expect(find.byKey(const Key('perm_notifications')), findsNothing);
  });

  testWidgets('карточка про точные будильники', (tester) async {
    final scheduler = FakeNotificationScheduler(exactAllowed: false);
    await pumpApp(tester, scheduler: scheduler, today: _today);
    await openReminders(tester);

    expect(find.byKey(const Key('perm_exact')), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(scheduler.exactRequests, 1);
  });

  testWidgets('кнопка проверки показывает уведомление', (tester) async {
    final scheduler = FakeNotificationScheduler();
    await pumpApp(tester, scheduler: scheduler, today: _today);
    await openReminders(tester);

    await tester.tap(find.byKey(const Key('reminders_help_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reminders_test_button')));
    await tester.pumpAndSettle();

    expect(scheduler.shownNow, ['Test notification']);
  });

  testWidgets('запланированные уведомления соответствуют списку',
      (tester) async {
    final scheduler = FakeNotificationScheduler();
    final reminders = FakeRemindersRepository(reminders: [sample('a', 'Звонок')]);
    await pumpApp(tester, reminders: reminders, scheduler: scheduler, today: _today);
    await tester.pumpAndSettle();

    expect(scheduler.scheduled.map((n) => n.title), ['Звонок']);
  });

  testWidgets('в задаче: «В срок» ставит напоминание и оно сохраняется',
      (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(tester, tasks: tasks, today: _today);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Tasks')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('task_title_field')), 'Отчёт');
    await tester.tap(find.byKey(const Key('task_date_today')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('task_remind_at_due')));
    await tester.tap(find.byKey(const Key('task_remind_at_due')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_save_button')));
    await tester.pumpAndSettle();

    // Срока по времени нет — напоминание на 09:00 того же дня.
    expect(
      tasks.visibleTasks.single.remindAt,
      WallTime(_today, 9 * 60),
    );
  });
}
