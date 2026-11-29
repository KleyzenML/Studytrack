import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/common.dart';

@TableIndex(name: 'idx_journal_entries_date', columns: {#entryDate})
class JournalEntries extends Table with TimestampColumns, SoftDeleteColumn {
  TextColumn get id => text()();
  TextColumn get mode => text()(); // free | structured
  TextColumn get title => text().nullable()();
  TextColumn get body => text().nullable()();

  /// Календарный день записи, формат YYYY-MM-DD (не зависит от часового пояса).
  TextColumn get entryDate => text()();

  /// Момент создания записи (UTC, мс).
  IntColumn get entryAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (mode IN ('free', 'structured'))",
      ];
}

/// Ответы на вопросы структурированного дневника. Любой вопрос можно
/// пропустить — тогда строки для него просто нет.
@TableIndex(name: 'idx_journal_answers_entry', columns: {#entryId})
class JournalAnswers extends Table {
  TextColumn get id => text()();
  TextColumn get entryId =>
      text().references(JournalEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionKey => text()();
  IntColumn get scaleValue => integer().nullable()(); // 1..5
  TextColumn get answerText => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {entryId, questionKey},
      ];

  @override
  List<String> get customConstraints => [
        'CHECK (scale_value IS NULL OR scale_value BETWEEN 1 AND 5)',
      ];
}
