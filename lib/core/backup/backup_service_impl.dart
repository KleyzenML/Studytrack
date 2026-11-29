import 'package:drift/drift.dart';

import 'package:studytrack/core/backup/backup_format.dart';
import 'package:studytrack/core/backup/backup_service.dart';
import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/database/seeds/builtin_trackers.dart';

/// Копия работает с таблицами «как есть», не зная их содержимого: так новые
/// таблицы и колонки попадают в копию сами, без правок здесь.
class BackupServiceImpl implements BackupService {
  BackupServiceImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  List<TableInfo<Table, dynamic>> get _tables => [
        for (final table in _db.allTables)
          if (!kBackupExcludedTables.contains(table.actualTableName)) table,
      ];

  @override
  Future<String> exportJson() async {
    final tables = <String, List<BackupRow>>{};
    for (final table in _tables) {
      final name = table.actualTableName;
      final rows = await _db
          .customSelect('SELECT * FROM "$name"', readsFrom: {table})
          .get();
      tables[name] = [for (final row in rows) Map<String, Object?>.of(row.data)];
    }
    return encodeBackup(
      schemaVersion: _db.schemaVersion,
      exportedAt: _clock(),
      tables: tables,
    );
  }

  @override
  BackupPreview preview(String json) {
    final file = parseBackup(json, currentSchemaVersion: _db.schemaVersion);
    _checkSchema(file);
    final counts = <String, int>{};
    file.tables.forEach((name, rows) {
      counts[name] = rows.where((row) => row['deleted_at'] == null).length;
    });
    return BackupPreview(
      exportedAt: file.exportedAt,
      schemaVersion: file.schemaVersion,
      counts: counts,
    );
  }

  /// Таблицы и колонки файла должны существовать в базе — проверяем до
  /// первого изменения.
  void _checkSchema(BackupFile file) {
    final known = {for (final t in _tables) t.actualTableName: t};
    for (final entry in file.tables.entries) {
      if (kBackupExcludedTables.contains(entry.key)) continue;
      final table = known[entry.key];
      if (table == null) {
        throw BackupException(BackupProblem.invalidData, 'unknown table ${entry.key}');
      }
      final columns = {for (final c in table.$columns) c.name};
      for (final row in entry.value) {
        for (final column in row.keys) {
          if (!columns.contains(column)) {
            throw BackupException(
              BackupProblem.invalidData,
              'unknown column ${entry.key}.$column',
            );
          }
        }
      }
    }
  }

  @override
  Future<void> restore(String json) async {
    final file = parseBackup(json, currentSchemaVersion: _db.schemaVersion);
    _checkSchema(file);

    await _db.transaction(() async {
      // Внешние ключи проверяем в конце, а не на каждой строке: порядок
      // вставки тогда не важен.
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      await _deleteEverything();

      for (final table in _tables) {
        final name = table.actualTableName;
        for (final row in file.tables[name] ?? const <BackupRow>[]) {
          if (row.isEmpty) continue;
          final columns = row.keys.toList();
          final sql = 'INSERT INTO "$name" '
              '(${columns.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(columns.length, '?').join(', ')})';
          await _db.customStatement(sql, [for (final c in columns) row[c]]);
        }
      }

      await _ensureBuiltinTrackers();

      // Нарушенные связи (например, ссылка на несуществующую цель) —
      // откатываем всё исключением.
      final violations = await _db.customSelect('PRAGMA foreign_key_check').get();
      if (violations.isNotEmpty) {
        throw const BackupException(BackupProblem.invalidData, 'foreign keys');
      }
    });

    // customStatement не сообщает экранам об изменениях — делаем это сами.
    _db.markTablesUpdated(_tables);
  }

  @override
  Future<void> deleteAll() async {
    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      await _deleteEverything();
      await _ensureBuiltinTrackers();
    });
    _db.markTablesUpdated(_tables);
  }

  Future<void> _deleteEverything() async {
    for (final table in _tables) {
      await _db.customStatement('DELETE FROM "${table.actualTableName}"');
    }
  }

  /// Встроенные показатели должны быть всегда (выключенные, пока пользователь
  /// их не включит). Недостающие создаём.
  Future<void> _ensureBuiltinTrackers() async {
    final existing = await _db.select(_db.trackers).get();
    final keys = {for (final row in existing) row.key};
    final now = _clock().toUtc().millisecondsSinceEpoch;
    for (final (index, def) in builtinTrackerDefs.indexed) {
      if (keys.contains(def.key)) continue;
      await _db.into(_db.trackers).insert(
            TrackersCompanion.insert(
              id: 'builtin_${def.key}',
              key: Value(def.key),
              name: def.name,
              valueType: def.valueType,
              unit: Value(def.unit),
              minValue: Value(def.minValue),
              maxValue: Value(def.maxValue),
              isBuiltin: const Value(true),
              isActive: const Value(false),
              sortOrder: Value(index),
              createdAt: now,
              updatedAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }
}
