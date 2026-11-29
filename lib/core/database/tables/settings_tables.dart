import 'package:drift/drift.dart';

/// Настройки приложения «ключ — значение» (язык, тема и т.д.).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
