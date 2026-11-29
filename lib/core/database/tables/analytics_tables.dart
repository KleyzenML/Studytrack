import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/common.dart';

class Trackers extends Table with TimestampColumns {
  TextColumn get id => text()();

  /// Ключ встроенного трекера (sleep, mood…); у пользовательских — null.
  TextColumn get key => text().nullable().unique()();
  TextColumn get name => text()();
  TextColumn get valueType => text()(); // number | scale | duration | boolean
  TextColumn get unit => text().nullable()();
  RealColumn get minValue => real().nullable()();
  RealColumn get maxValue => real().nullable()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (value_type IN ('number', 'scale', 'duration', 'boolean'))",
      ];
}

/// Одно значение трекера в день (уникальная пара трекер + дата).
@TableIndex(name: 'idx_analytics_entries_date', columns: {#entryDate})
class AnalyticsEntries extends Table with TimestampColumns {
  TextColumn get id => text()();

  /// Удаление трекера вместе с историей — только после подтверждения
  /// пользователя (логика в слое domain).
  TextColumn get trackerId =>
      text().references(Trackers, #id, onDelete: KeyAction.cascade)();

  /// YYYY-MM-DD.
  TextColumn get entryDate => text()();
  RealColumn get value => real()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {trackerId, entryDate},
      ];
}
