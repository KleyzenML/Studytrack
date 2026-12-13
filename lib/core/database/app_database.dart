import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:studytrack/core/database/seeds/builtin_trackers.dart';
import 'package:studytrack/core/database/tables/analytics_tables.dart';
import 'package:studytrack/core/database/tables/categories_tables.dart';
import 'package:studytrack/core/database/tables/goals_tables.dart';
import 'package:studytrack/core/database/tables/journal_tables.dart';
import 'package:studytrack/core/database/tables/letters_tables.dart';
import 'package:studytrack/core/database/tables/notes_tables.dart';
import 'package:studytrack/core/database/tables/settings_tables.dart';
import 'package:studytrack/core/database/tables/tasks_tables.dart';
import 'package:studytrack/core/utils/clock.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Notes,
    Tags,
    NoteTags,
    JournalEntries,
    JournalAnswers,
    SealedLetters,
    Tasks,
    Reminders,
    Goals,
    GoalMilestones,
    GoalTasks,
    Achievements,
    Trackers,
    AnalyticsEntries,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Боевая база: файл во внутреннем хранилище приложения.
  /// Боевая база. На телефоне — файл во внутреннем хранилище приложения,
  /// в браузере — SQLite (WebAssembly) в хранилище сайта. Два файла для веба
  /// лежат в папке web/: sqlite3.wasm и drift_worker.js.
  factory AppDatabase.open() => AppDatabase(
        driftDatabase(
          name: 'studytrack',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  /// Версия схемы. Увеличивается при каждом изменении таблиц, и для
  /// каждого изменения пишется шаг миграции + тест.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedBuiltinTrackers();
        },
        onUpgrade: (m, from, to) async {
          // Шаги миграций. Каждый выполняется, если база старше его версии.
          // v2: «Письмо себе».
          if (from < 2) {
            await m.createTable(sealedLetters);
          }
          // v3: дата выполнения этапа цели.
          if (from < 3) {
            await m.addColumn(goalMilestones, goalMilestones.doneAt);
          }
        },
        beforeOpen: (details) async {
          // В SQLite внешние ключи по умолчанию выключены.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedBuiltinTrackers() async {
    final now = nowUtcMs();
    await batch((b) {
      b.insertAll(
        trackers,
        [
          for (final (index, def) in builtinTrackerDefs.indexed)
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
        ],
      );
    });
  }
}
