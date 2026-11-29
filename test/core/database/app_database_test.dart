// У drift и flutter_test есть одноимённый матчер isNull; берём его из flutter_test.
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('создание базы', () {
    test('создаются 7 встроенных трекеров, все неактивны', () async {
      final rows = await db.select(db.trackers).get();

      expect(rows, hasLength(7));
      expect(rows.every((t) => t.isBuiltin), isTrue);
      expect(rows.every((t) => !t.isActive), isTrue);
      expect(
        rows.map((t) => t.key).toSet(),
        {
          'sleep',
          'mood',
          'energy',
          'water',
          'activity',
          'social_media',
          'study',
        },
      );
    });

    test('схема версии 3', () {
      expect(db.schemaVersion, 3);
    });
  });

  group('целостность данных', () {
    test('нельзя сослаться на несуществующую категорию', () async {
      final insert = db.into(db.notes).insert(
            NotesCompanion.insert(
              id: 'n1',
              categoryId: const Value('missing'),
              createdAt: 1,
              updatedAt: 1,
            ),
          );

      await expectLater(insert, throwsA(anything));
    });

    test('удаление категории не удаляет заметку, а сбрасывает категорию',
        () async {
      await db.into(db.categories).insert(
            CategoriesCompanion.insert(id: 'c1', kind: 'note', name: 'Идеи'),
          );
      await db.into(db.notes).insert(
            NotesCompanion.insert(
              id: 'n1',
              categoryId: const Value('c1'),
              createdAt: 1,
              updatedAt: 1,
            ),
          );

      await (db.delete(db.categories)..where((c) => c.id.equals('c1'))).go();

      final note = await (db.select(db.notes)..where((n) => n.id.equals('n1')))
          .getSingle();
      expect(note.categoryId, isNull);
    });

    test('удаление записи дневника удаляет её ответы', () async {
      await db.into(db.journalEntries).insert(
            JournalEntriesCompanion.insert(
              id: 'j1',
              mode: 'structured',
              entryDate: '2026-11-14',
              entryAt: 1,
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      await db.into(db.journalAnswers).insert(
            JournalAnswersCompanion.insert(
              id: 'a1',
              entryId: 'j1',
              questionKey: 'mood',
              scaleValue: const Value(4),
            ),
          );

      await (db.delete(db.journalEntries)..where((e) => e.id.equals('j1')))
          .go();

      expect(await db.select(db.journalAnswers).get(), isEmpty);
    });

    test('показатель трекера в день может быть только один', () async {
      Future<int> insertEntry(String id) {
        return db.into(db.analyticsEntries).insert(
              AnalyticsEntriesCompanion.insert(
                id: id,
                trackerId: 'builtin_mood',
                entryDate: '2026-11-14',
                value: 4,
                createdAt: 1,
                updatedAt: 1,
              ),
            );
      }

      await insertEntry('e1');
      await expectLater(insertEntry('e2'), throwsA(anything));
    });

    test('недопустимый приоритет задачи отклоняется', () async {
      final insert = db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't1',
              title: 'Тест',
              priority: const Value('urgent'),
              createdAt: 1,
              updatedAt: 1,
            ),
          );

      await expectLater(insert, throwsA(anything));
    });

    test('прогресс цели вне диапазона 0..100 отклоняется', () async {
      final insert = db.into(db.goals).insert(
            GoalsCompanion.insert(
              id: 'g1',
              title: 'Цель',
              horizon: 'short',
              manualProgress: const Value(150),
              createdAt: 1,
              updatedAt: 1,
            ),
          );

      await expectLater(insert, throwsA(anything));
    });
  });
}
