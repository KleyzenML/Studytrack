import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Reminder есть и в базе, и в домене: берём доменный.
import 'package:studytrack/core/database/app_database.dart' hide Reminder;
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/reminders/data/reminders_repository_impl.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';
import 'package:studytrack/features/tasks/domain/task.dart' as domain;
import 'package:studytrack/shared/models/recurrence.dart';

void main() {
  late AppDatabase db;
  late RemindersRepositoryImpl reminders;
  late TasksRepositoryImpl tasks;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 18, 10);
    reminders = RemindersRepositoryImpl(db, clock: () => now);
    tasks = TasksRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<Reminder>> all() => reminders.watchReminders().first;

  WallTime at(String iso) => WallTime.parse(iso);

  test('создаёт самостоятельное напоминание', () async {
    final id = await reminders.save(
      ReminderDraft(title: ' Выпить воды ', remindAt: at('2026-11-19T09:00')),
    );

    final list = await all();
    expect(list.single.id, id);
    expect(list.single.title, 'Выпить воды');
    expect(list.single.remindAt, at('2026-11-19T09:00'));
    expect(list.single.isLinked, isFalse);
    expect(list.single.isEnabled, isTrue);
    expect(list.single.notificationId, greaterThan(0));
  });

  test('неполный черновик отклоняется', () async {
    expect(
      () => reminders.save(ReminderDraft(title: ' ', remindAt: at('2026-11-19T09:00'))),
      throwsArgumentError,
    );
  });

  test('номера уведомлений уникальны', () async {
    for (var i = 0; i < 5; i++) {
      await reminders.save(
        ReminderDraft(title: 'n$i', remindAt: at('2026-11-19T09:00')),
      );
    }
    final ids = (await all()).map((r) => r.notificationId).toList();
    expect(ids.toSet(), hasLength(5));
  });

  test('обновление сохраняет номер уведомления и повтор', () async {
    final id = await reminders.save(
      ReminderDraft(
        title: 'a',
        remindAt: at('2026-11-19T09:00'),
        repeat: const Recurrence(type: RecurrenceType.daily),
      ),
    );
    final first = (await all()).single;

    await reminders.save(
      ReminderDraft(
        id: id,
        title: 'b',
        remindAt: at('2026-11-20T10:30'),
        repeat: const Recurrence(type: RecurrenceType.weekly),
      ),
    );
    final second = (await all()).single;
    expect(second.notificationId, first.notificationId);
    expect(second.title, 'b');
    expect(second.remindAt, at('2026-11-20T10:30'));
    expect(second.repeat?.type, RecurrenceType.weekly);
  });

  test('включение и выключение, удаление', () async {
    final id = await reminders.save(
      ReminderDraft(title: 'a', remindAt: at('2026-11-19T09:00')),
    );
    await reminders.setEnabled(id, enabled: false);
    expect((await all()).single.isEnabled, isFalse);
    expect((await all()).single.isLive, isFalse);

    await reminders.delete(id);
    expect(await all(), isEmpty);
    expect(await reminders.getReminder(id), isNull);
  });

  group('напоминание задачи', () {
    Future<String> taskWithReminder({String? remind}) {
      return tasks.save(
        domain.TaskDraft(
          title: 'Сдать отчёт',
          dueDate: LocalDate(2026, 11, 20),
          remindAt: remind == null ? null : at(remind),
        ),
      );
    }

    test('создаётся вместе с задачей и видно в обоих местах', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');

      final task = (await tasks.getTask(id))!;
      expect(task.remindAt, at('2026-11-20T08:00'));

      final r = (await all()).single;
      expect(r.isLinked, isTrue);
      expect(r.taskId, id);
      expect(r.title, 'Сдать отчёт');
      expect(r.taskActive, isTrue);
    });

    test('изменение и снятие напоминания в редакторе задачи', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');

      await tasks.save(
        domain.TaskDraft(
          id: id,
          title: 'Сдать отчёт',
          remindAt: at('2026-11-20T07:15'),
        ),
      );
      expect((await all()).single.remindAt, at('2026-11-20T07:15'));
      expect(await all(), hasLength(1)); // не плодится

      await tasks.save(domain.TaskDraft(id: id, title: 'Сдать отчёт'));
      expect(await all(), isEmpty);
      expect((await tasks.getTask(id))!.remindAt, isNull);
    });

    test('название берётся из задачи', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');
      await tasks.save(
        domain.TaskDraft(id: id, title: 'Новое имя', remindAt: at('2026-11-20T08:00')),
      );
      expect((await all()).single.title, 'Новое имя');
    });

    test('выполненная задача — напоминание не живое, возврат оживляет', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');

      await tasks.setStatus(id, domain.TaskStatus.done);
      expect((await all()).single.taskActive, isFalse);
      expect((await all()).single.isLive, isFalse);

      await tasks.setStatus(id, domain.TaskStatus.todo);
      expect((await all()).single.isLive, isTrue);
    });

    test('удалённая задача скрывает напоминание, восстановление возвращает', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');

      await tasks.softDelete(id);
      expect(await all(), isEmpty);

      await tasks.restore(id);
      expect(await all(), hasLength(1));
    });

    test('окончательная очистка задачи убирает напоминание', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');
      await tasks.softDelete(id);
      now = now.add(const Duration(days: 31));
      await tasks.purgeDeleted(olderThan: const Duration(days: 30));

      final rows = await db.select(db.reminders).get();
      expect(rows, isEmpty);
    });

    test('повторяющаяся задача переносит напоминание с тем же сдвигом', () async {
      final id = await tasks.save(
        domain.TaskDraft(
          title: 'Зарядка',
          dueDate: LocalDate(2026, 11, 18),
          recurrence: const Recurrence(type: RecurrenceType.weekly),
          remindAt: at('2026-11-18T07:30'),
        ),
      );

      await tasks.setStatus(id, domain.TaskStatus.done);

      final list = await all();
      expect(list, hasLength(2));
      final next = list.firstWhere((r) => r.taskId != id);
      expect(next.remindAt, at('2026-11-25T07:30'));
      expect(next.isLive, isTrue);
      expect(list.firstWhere((r) => r.taskId == id).isLive, isFalse);
    });

    test('отмена выполнения убирает напоминание следующей задачи', () async {
      final id = await tasks.save(
        domain.TaskDraft(
          title: 'Зарядка',
          dueDate: LocalDate(2026, 11, 18),
          recurrence: const Recurrence(type: RecurrenceType.weekly),
          remindAt: at('2026-11-18T07:30'),
        ),
      );
      await tasks.setStatus(id, domain.TaskStatus.done);
      await tasks.setStatus(id, domain.TaskStatus.todo);

      final list = await all();
      expect(list, hasLength(1));
      expect(list.single.taskId, id);
    });

    test('напоминания не смешиваются: у задачи не больше одного', () async {
      final id = await taskWithReminder(remind: '2026-11-20T08:00');
      await tasks.save(
        domain.TaskDraft(id: id, title: 'Сдать отчёт', remindAt: at('2026-11-20T09:00')),
      );
      final rows = await db.select(db.reminders).get();
      expect(rows.where((r) => r.taskId == id), hasLength(1));
    });
  });
}
