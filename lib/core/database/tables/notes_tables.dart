import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/categories_tables.dart';
import 'package:studytrack/core/database/tables/common.dart';

@TableIndex(name: 'idx_notes_pinned_updated', columns: {#isPinned, #updatedAt})
@TableIndex(name: 'idx_notes_category', columns: {#categoryId})
class Notes extends Table with TimestampColumns, SoftDeleteColumn {
  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content => text().withDefault(const Constant(''))();

  /// При удалении категории заметка остаётся, категория сбрасывается.
  TextColumn get categoryId => text().nullable().references(
        Categories,
        #id,
        onDelete: KeyAction.setNull,
      )();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Связь «многие ко многим». Удаляется только связь, не заметка и не тег.
class NoteTags extends Table {
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {noteId, tagId};
}
