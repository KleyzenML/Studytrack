import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/common.dart';
import 'package:studytrack/core/database/tables/tasks_tables.dart';

class Goals extends Table with TimestampColumns, SoftDeleteColumn {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get horizon => text()(); // short | mid | long

  /// YYYY-MM-DD.
  TextColumn get deadline => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();

  /// Ручной прогресс 0..100; используется, только если нет этапов.
  IntColumn get manualProgress => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (horizon IN ('short', 'mid', 'long'))",
        "CHECK (status IN ('active', 'achieved', 'paused', 'cancelled'))",
        'CHECK (manual_progress IS NULL OR manual_progress BETWEEN 0 AND 100)',
      ];
}

@TableIndex(name: 'idx_goal_milestones_goal', columns: {#goalId, #sortOrder})
class GoalMilestones extends Table {
  TextColumn get id => text()();
  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get dueDate => text().nullable()();

  /// Когда этап отмечен выполненным (UTC, мс). null — не выполнен. Нужен для
  /// ленты «Что я уже сделал» и недельного обзора.
  IntColumn get doneAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Связь цели и задач. Удаляется только связь, сами задачи остаются.
class GoalTasks extends Table {
  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.cascade)();
  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {goalId, taskId};
}

@TableIndex(name: 'idx_achievements_date', columns: {#achievedOn})
class Achievements extends Table with TimestampColumns, SoftDeleteColumn {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// YYYY-MM-DD.
  TextColumn get achievedOn => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Достижение переживает удаление цели.
  TextColumn get goalId => text().nullable().references(
        Goals,
        #id,
        onDelete: KeyAction.setNull,
      )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
