import 'package:drift/drift.dart';

/// Категории для заметок и задач (поле [kind] разделяет их).
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // note | task
  TextColumn get name => text()();
  TextColumn get color => text().nullable()();
  TextColumn get icon => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (kind IN ('note', 'task'))",
      ];
}
