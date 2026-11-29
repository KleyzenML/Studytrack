import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';
import 'package:studytrack/features/tasks/domain/recurrence.dart';
import 'package:studytrack/features/tasks/domain/task.dart' as domain;

void main() {
  late AppDatabase db;
  late TasksRepositoryImpl repository;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 18, 10); // местное время
    repository = TasksRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<domain.Task>> tasks() => repository.watchTasks().first;

  test('создаёт задачу со всеми полями и подзадачами', () async {
    final id = await repository.save(
      domain.TaskDraft(
        title: ' Сдать отчёт ',
        description: 'до обеда',
        dueDate: LocalDate(2026, 11, 20),
        dueMinutes: 9 * 60 + 30,
        priority: domain.TaskPriority.high,
        subtasks: const [
          domain.SubtaskDraft(title: 'Таблица'),
          domain.SubtaskDraft(title: '   '), // пустая отбрасывается
          domain.SubtaskDraft(title: 'Выводы', isDone: true),
        ],
      ),
    );

    final task = (await tasks()).single;
    expect(task.id, id);
    expect(task.title, 'Сдать отчёт');
    expect(task.dueDate, LocalDate(2026, 11, 20));
    expect(task.dueMinutes, 570);
    expect(task.priority, domain.TaskPriority.high);
    expect(task.subtasks.map((s) => s.title), ['Таблица', 'Выводы']);
    expect(task.subtasks.map((s) => s.isDone), [false, true]);
    expect(task.status, domain.TaskStatus.todo);
  });

  test('неполный черновик отклоняется', () async {
    expect(
      () => repository.save(const domain.TaskDraft(title: '')),
      throwsArgumentError,
    );
  });

  test('обновление синхронизирует подзадачи', () async {
    final id = await repository.save(
      const domain.TaskDraft(
        title: 'T',
        subtasks: [
          domain.SubtaskDraft(title: 'a'),
          domain.SubtaskDraft(title: 'b'),
        ],
      ),
    );
    final first = (await repository.getTask(id))!;
    final a = first.subtasks[0];

    await repository.save(
      domain.TaskDraft(
        id: id,
        title: 'T2',
        subtasks: [
          domain.SubtaskDraft(id: a.id, title: 'a!', isDone: true),
          const domain.SubtaskDraft(title: 'c'),
        ],
      ),
    );

    final task = (await repository.getTask(id))!;
    expect(task.title, 'T2');
    expect(task.subtasks.map((s) => s.title), ['a!', 'c']);
    expect(task.subtasks.first.id, a.id);
    expect(task.subtasks.first.isDone, isTrue);
    // подзадачи не попадают в верхний уровень
    expect(await tasks(), hasLength(1));
  });

  test('выполнение ставит статус и время; возврат снимает', () async {
    final id = await repository.save(const domain.TaskDraft(title: 'T'));

    expect(await repository.setStatus(id, domain.TaskStatus.done), isNull);
    var task = (await repository.getTask(id))!;
    expect(task.isDone, isTrue);
    expect(task.completedAt, isNotNull);

    await repository.setStatus(id, domain.TaskStatus.todo);
    task = (await repository.getTask(id))!;
    expect(task.isTodo, isTrue);
    expect(task.completedAt, isNull);
  });

  group('повторение', () {
    Future<String> weekly() => repository.save(
          domain.TaskDraft(
            title: 'Зарядка',
            dueDate: LocalDate(2026, 11, 18),
            dueMinutes: 480,
            recurrence: const Recurrence(type: RecurrenceType.weekly),
            subtasks: const [domain.SubtaskDraft(title: 'шаг', isDone: true)],
          ),
        );

    test('выполнение создаёт следующую с теми же полями', () async {
      final id = await weekly();

      final next = await repository.setStatus(id, domain.TaskStatus.done);
      expect(next, LocalDate(2026, 11, 25));

      final all = await tasks();
      expect(all, hasLength(2));
      final spawned = all.firstWhere((t) => t.id != id);
      expect(spawned.title, 'Зарядка');
      expect(spawned.dueDate, LocalDate(2026, 11, 25));
      expect(spawned.dueMinutes, 480);
      expect(spawned.isTodo, isTrue);
      expect(spawned.subtasks.single.isDone, isFalse); // отметки сброшены
      expect(spawned.recurrence?.spawnedId, isNull);
    });

    test('повторное выполнение не плодит копии', () async {
      final id = await weekly();
      await repository.setStatus(id, domain.TaskStatus.done);
      await repository.setStatus(id, domain.TaskStatus.done);
      expect(await tasks(), hasLength(2));
    });

    test('отмена выполнения убирает следующую задачу', () async {
      final id = await weekly();
      await repository.setStatus(id, domain.TaskStatus.done);
      await repository.setStatus(id, domain.TaskStatus.todo);

      final all = await tasks();
      expect(all, hasLength(1));
      expect(all.single.id, id);
      expect(all.single.recurrence?.spawnedId, isNull);
    });

    test('тронутую следующую задачу не удаляем', () async {
      final id = await weekly();
      await repository.setStatus(id, domain.TaskStatus.done);
      final spawned = (await tasks()).firstWhere((t) => t.id != id);
      await repository.setStatus(spawned.id, domain.TaskStatus.cancelled);

      await repository.setStatus(id, domain.TaskStatus.todo);
      expect(await tasks(), hasLength(2));
    });

    test('отмена задачи завершает серию', () async {
      final id = await weekly();
      await repository.setStatus(id, domain.TaskStatus.cancelled);
      expect(await tasks(), hasLength(1));
    });

    test('ежемесячная запоминает число месяца', () async {
      final id = await repository.save(
        domain.TaskDraft(
          title: 'Платёж',
          dueDate: LocalDate(2026, 1, 31),
          recurrence: const Recurrence(type: RecurrenceType.monthly),
        ),
      );
      now = DateTime(2026, 1, 31, 10);
      await repository.setStatus(id, domain.TaskStatus.done);
      final feb = (await tasks()).firstWhere((t) => t.id != id);
      expect(feb.dueDate, LocalDate(2026, 2, 28));
      expect(feb.recurrence?.dayOfMonth, 31);
    });
  });

  test('перенос меняет только дату', () async {
    final id = await repository.save(
      domain.TaskDraft(
        title: 'T',
        dueDate: LocalDate(2026, 11, 1),
        dueMinutes: 600,
      ),
    );
    await repository.reschedule([id], LocalDate(2026, 11, 18));
    final task = (await repository.getTask(id))!;
    expect(task.dueDate, LocalDate(2026, 11, 18));
    expect(task.dueMinutes, 600);
  });

  test('мягкое удаление, восстановление и очистка через 30 дней', () async {
    final id = await repository.save(const domain.TaskDraft(title: 'T'));

    await repository.softDelete(id);
    expect(await tasks(), isEmpty);
    expect(await repository.getTask(id), isNull);

    await repository.restore(id);
    expect(await tasks(), hasLength(1));

    await repository.softDelete(id);
    now = now.add(const Duration(days: 29));
    expect(await repository.purgeDeleted(olderThan: const Duration(days: 30)), 0);
    now = now.add(const Duration(days: 2));
    expect(await repository.purgeDeleted(olderThan: const Duration(days: 30)), 1);
  });

  test('подзадачи удалённой задачи не всплывают списком', () async {
    final id = await repository.save(
      const domain.TaskDraft(
        title: 'T',
        subtasks: [domain.SubtaskDraft(title: 's')],
      ),
    );
    await repository.softDelete(id);
    expect(await tasks(), isEmpty);
  });

  group('категории', () {
    test('создание без дублей, переименование, удаление', () async {
      final a = await repository.createCategory('  Учёба ');
      final again = await repository.createCategory('учёба');
      expect(again.id, a.id);

      expect(await repository.renameCategory(a.id, 'Работа'), isTrue);
      final b = await repository.createCategory('Дом');
      expect(await repository.renameCategory(b.id, 'работа'), isFalse);

      final id = await repository.save(
        domain.TaskDraft(title: 'T', categoryId: a.id),
      );
      await repository.deleteCategory(a.id);
      expect((await repository.getTask(id))!.categoryId, isNull);
      expect(
        (await repository.watchCategories().first).map((c) => c.name),
        ['Дом'],
      );
    });

    test('категории задач не смешиваются с категориями заметок', () async {
      await repository.createCategory('Общая');
      final rows = await db.select(db.categories).get();
      expect(rows.single.kind, 'task');
    });
  });
}
