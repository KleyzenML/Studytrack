import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/categories_tables.dart';
import 'package:studytrack/core/database/tables/common.dart';

@TableIndex(name: 'idx_tasks_due_status', columns: {#dueDate, #status})
@TableIndex(name: 'idx_tasks_parent', columns: {#parentId})
class Tasks extends Table with TimestampColumns, SoftDeleteColumn {
  TextColumn get id => text()();

  /// Подзадача ссылается на родителя (один уровень вложенности).
  TextColumn get parentId => text().nullable().references(
        Tasks,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// YYYY-MM-DD, null — задача без даты.
  TextColumn get dueDate => text().nullable()();

  /// HH:mm, null — без времени.
  TextColumn get dueTime => text().nullable()();
  IntColumn get plannedDurationMin => integer().nullable()();
  TextColumn get priority => text().withDefault(const Constant('medium'))();
  TextColumn get status => text().withDefault(const Constant('todo'))();
  TextColumn get categoryId => text().nullable().references(
        Categories,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// Правило повторения в JSON (null — не повторяется).
  TextColumn get recurrence => text().nullable()();
  IntColumn get completedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (priority IN ('low', 'medium', 'high'))",
        "CHECK (status IN ('todo', 'done', 'cancelled'))",
      ];
}

@TableIndex(name: 'idx_reminders_when', columns: {#remindLocal, #isEnabled})
class Reminders extends Table with TimestampColumns {
  TextColumn get id => text()();
  TextColumn get taskId => text().nullable().references(
        Tasks,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get title => text()();

  /// Стеновое время YYYY-MM-DDTHH:mm: «08:00» остаётся «08:00»
  /// при смене часового пояса.
  TextColumn get remindLocal => text()();
  TextColumn get repeatRule => text().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  /// Числовой идентификатор уведомления в Android (уникальный).
  IntColumn get notificationId => integer().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
