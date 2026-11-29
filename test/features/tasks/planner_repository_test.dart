import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';
import 'package:studytrack/features/tasks/domain/task.dart' as domain;

void main() {
  late AppDatabase db;
  late TasksRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = TasksRepositoryImpl(db, clock: () => DateTime(2026, 11, 18, 10));
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> dated() => repository.save(
        domain.TaskDraft(title: 'T', dueDate: LocalDate(2026, 11, 18)),
      );

  test('задаёт время и длительность', () async {
    final id = await dated();
    await repository.setSchedule(id, dueMinutes: 9 * 60 + 30, durationMin: 45);

    final task = (await repository.getTask(id))!;
    expect(task.dueMinutes, 570);
    expect(task.plannedDurationMin, 45);
    expect(task.dueDate, LocalDate(2026, 11, 18)); // дата не тронута
  });

  test('убирает время и длительность', () async {
    final id = await dated();
    await repository.setSchedule(id, dueMinutes: 600, durationMin: 30);
    await repository.setSchedule(id, dueMinutes: null, durationMin: null);

    final task = (await repository.getTask(id))!;
    expect(task.dueMinutes, isNull);
    expect(task.plannedDurationMin, isNull);
  });

  test('время без даты задать нельзя', () async {
    final id = await repository.save(const domain.TaskDraft(title: 'T'));
    expect(
      () => repository.setSchedule(id, dueMinutes: 600, durationMin: null),
      throwsArgumentError,
    );
  });

  test('неверные значения отклоняются', () async {
    final id = await dated();
    expect(
      () => repository.setSchedule(id, dueMinutes: 24 * 60, durationMin: null),
      throwsArgumentError,
    );
    expect(
      () => repository.setSchedule(id, dueMinutes: 600, durationMin: 0),
      throwsArgumentError,
    );
  });

  test('длительность сохраняется через редактор (save)', () async {
    final id = await repository.save(
      domain.TaskDraft(
        title: 'T',
        dueDate: LocalDate(2026, 11, 18),
        dueMinutes: 600,
        plannedDurationMin: 90,
      ),
    );
    expect((await repository.getTask(id))!.plannedDurationMin, 90);
  });

  test('несуществующая задача — тихо ничего', () async {
    await repository.setSchedule('нет', dueMinutes: null, durationMin: 30);
  });
}
