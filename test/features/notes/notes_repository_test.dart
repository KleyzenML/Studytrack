import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/features/notes/data/notes_repository_impl.dart';
// Тип Note есть и в базе данных, и в домене, поэтому домен — с приставкой.
import 'package:studytrack/features/notes/domain/note.dart' as domain;

void main() {
  late AppDatabase db;
  late NotesRepositoryImpl repository;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 11, 15, 10);
    repository = NotesRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<domain.Note>> notes() => repository.watchNotes().first;

  group('сохранение', () {
    test('создаёт заметку с датами создания и изменения', () async {
      final id = await repository.save(
        const domain.NoteDraft(title: ' Идея ', content: 'Текст'),
      );

      final list = await notes();
      expect(list, hasLength(1));
      expect(list.single.id, id);
      expect(list.single.title, 'Идея'); // заголовок обрезается
      expect(list.single.content, 'Текст');
      expect(list.single.createdAt, now);
      expect(list.single.updatedAt, now);
      expect(list.single.isPinned, isFalse);
    });

    test('обновление сохраняет дату создания и меняет дату изменения', () async {
      final id = await repository.save(const domain.NoteDraft(title: 'v1'));
      final later = now.add(const Duration(hours: 2));
      now = later;

      await repository.save(domain.NoteDraft(id: id, title: 'v2'));

      final note = (await notes()).single;
      expect(note.title, 'v2');
      expect(note.createdAt, DateTime.utc(2026, 11, 15, 10));
      expect(note.updatedAt, later);
    });

    test('пустую заметку отклоняет', () async {
      await expectLater(
        repository.save(const domain.NoteDraft(title: '  ', content: '\n')),
        throwsArgumentError,
      );
      expect(await notes(), isEmpty);
    });

    test('getNote возвращает заметку с тегами, для чужого id — null', () async {
      final id = await repository.save(
        const domain.NoteDraft(title: 'a', tagNames: ['б', 'а']),
      );

      final note = await repository.getNote(id);
      expect(note, isNotNull);
      expect(note!.tags.map((t) => t.name).toList(), ['а', 'б']);
      expect(await repository.getNote('нет-такой'), isNull);
    });
  });

  group('теги', () {
    test('нормализуются и не дублируются', () async {
      await repository.save(
        const domain.NoteDraft(
          title: 'a',
          tagNames: ['Идеи', '#идеи ', 'work', '  '],
        ),
      );

      final note = (await notes()).single;
      expect(note.tags.map((t) => t.name).toList(), ['work', 'идеи']);
      expect(await db.select(db.tags).get(), hasLength(2));
    });

    test('тег удаляется, когда его не осталось ни у одной заметки', () async {
      final id = await repository.save(
        const domain.NoteDraft(title: 'a', tagNames: ['x']),
      );
      await repository.save(domain.NoteDraft(id: id, title: 'a'));

      expect(await db.select(db.tags).get(), isEmpty);
      expect((await notes()).single.tags, isEmpty);
    });

    test('общий тег остаётся, пока он есть у другой заметки', () async {
      final first = await repository.save(
        const domain.NoteDraft(title: 'a', tagNames: ['общий']),
      );
      await repository.save(
        const domain.NoteDraft(title: 'b', tagNames: ['общий']),
      );

      await repository.save(domain.NoteDraft(id: first, title: 'a'));

      expect(await db.select(db.tags).get(), hasLength(1));
    });
  });

  group('закрепление', () {
    test('меняет флаг, но не дату изменения', () async {
      final id = await repository.save(const domain.NoteDraft(title: 'a'));
      now = now.add(const Duration(days: 1));

      await repository.setPinned(id, pinned: true);

      final note = (await notes()).single;
      expect(note.isPinned, isTrue);
      expect(note.updatedAt, DateTime.utc(2026, 11, 15, 10));
    });
  });

  group('удаление и восстановление', () {
    test('мягкое удаление скрывает заметку, но строка остаётся в базе', () async {
      final id = await repository.save(const domain.NoteDraft(title: 'a'));

      await repository.softDelete(id);

      expect(await notes(), isEmpty);
      expect(await repository.getNote(id), isNull);
      expect(await db.select(db.notes).get(), hasLength(1));
    });

    test('восстановление возвращает заметку вместе с тегами', () async {
      final id = await repository.save(
        const domain.NoteDraft(title: 'a', tagNames: ['x']),
      );
      await repository.softDelete(id);

      await repository.restore(id);

      final note = (await notes()).single;
      expect(note.id, id);
      expect(note.tags.map((t) => t.name).toList(), ['x']);
    });

    test('очистка стирает только удалённое дольше срока', () async {
      final old = await repository.save(
        const domain.NoteDraft(title: 'старая', tagNames: ['только-у-старой']),
      );
      final recent = await repository.save(
        const domain.NoteDraft(title: 'недавняя'),
      );
      final live = await repository.save(const domain.NoteDraft(title: 'живая'));

      await repository.softDelete(old); // день 0
      now = now.add(const Duration(days: 20));
      await repository.softDelete(recent); // день 20
      now = now.add(const Duration(days: 11)); // день 31

      final removed = await repository.purgeDeleted(
        olderThan: const Duration(days: 30),
      );

      expect(removed, 1);
      final rows = await db.select(db.notes).get();
      expect(rows.map((n) => n.id).toSet(), {recent, live});
      // Теги и связи стёртой заметки тоже ушли.
      expect(await db.select(db.tags).get(), isEmpty);
      expect(await db.select(db.noteTags).get(), isEmpty);
    });

    test('очистка ничего не трогает, если удалённых нет', () async {
      await repository.save(const domain.NoteDraft(title: 'a'));
      final removed = await repository.purgeDeleted(
        olderThan: const Duration(days: 30),
      );
      expect(removed, 0);
      expect(await notes(), hasLength(1));
    });
  });

  group('категории', () {
    test('создаются, обрезаются и не дублируются без учёта регистра', () async {
      final first = await repository.createCategory('  Работа ');
      final again = await repository.createCategory('работа');

      expect(first.name, 'Работа');
      expect(again.id, first.id);
      final all = await repository.watchCategories().first;
      expect(all.map((c) => c.name).toList(), ['Работа']);
    });

    test('идут в порядке создания', () async {
      await repository.createCategory('Б');
      await repository.createCategory('А');

      final all = await repository.watchCategories().first;
      expect(all.map((c) => c.name).toList(), ['Б', 'А']);
    });

    test('пустое название отклоняется', () async {
      await expectLater(repository.createCategory('   '), throwsArgumentError);
    });

    test('переименование: успех, дубль и пустое имя', () async {
      final a = await repository.createCategory('Дом');
      await repository.createCategory('Учёба');

      expect(await repository.renameCategory(a.id, 'Семья'), isTrue);
      expect(await repository.renameCategory(a.id, 'учёба'), isFalse);
      expect(await repository.renameCategory(a.id, '  '), isFalse);

      final names =
          (await repository.watchCategories().first).map((c) => c.name).toList();
      expect(names, ['Семья', 'Учёба']);
    });

    test('удаление категории не удаляет заметку, а снимает категорию', () async {
      final category = await repository.createCategory('Идеи');
      final id = await repository.save(
        domain.NoteDraft(title: 'a', categoryId: category.id),
      );
      expect((await notes()).single.categoryId, category.id);

      await repository.deleteCategory(category.id);

      final note = (await notes()).single;
      expect(note.id, id);
      expect(note.categoryId, isNull);
    });
  });

  group('поток заметок', () {
    test('присылает новое состояние после изменения', () async {
      final emissions = <int>[];
      final subscription =
          repository.watchNotes().listen((list) => emissions.add(list.length));
      // Ждём первую (пустую) выборку, и только потом пишем.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await repository.save(const domain.NoteDraft(title: 'a'));
      await repository.save(const domain.NoteDraft(title: 'b'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await subscription.cancel();

      expect(emissions.first, 0);
      expect(emissions.last, 2);
    });
  });

  test('данные сохраняются после «перезапуска» (база в файле)', () async {
    // Тест нарочно открывает один файл дважды подряд (имитация перезапуска),
    // первая база к этому моменту уже закрыта.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
    final dir = Directory.systemTemp.createTempSync('studytrack_notes_');
    final file = File('${dir.path}${Platform.pathSeparator}test.sqlite');

    try {
      final first = AppDatabase(NativeDatabase(file));
      final firstRepository = NotesRepositoryImpl(first, clock: () => now);
      final category = await firstRepository.createCategory('Идеи');
      final id = await firstRepository.save(
        domain.NoteDraft(
          title: 'Переживёт перезапуск',
          content: 'Текст',
          categoryId: category.id,
          tagNames: const ['важное'],
          isPinned: true,
        ),
      );
      await first.close();

      final second = AppDatabase(NativeDatabase(file));
      final secondRepository = NotesRepositoryImpl(second, clock: () => now);
      final note = await secondRepository.getNote(id);
      final trackers = await second.select(second.trackers).get();
      await second.close();

      expect(note, isNotNull);
      expect(note!.title, 'Переживёт перезапуск');
      expect(note.content, 'Текст');
      expect(note.categoryId, category.id);
      expect(note.isPinned, isTrue);
      expect(note.tags.map((t) => t.name).toList(), ['важное']);
      // Встроенные трекеры при повторном открытии не дублируются.
      expect(trackers, hasLength(7));
    } finally {
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {
        // Windows иногда держит файл ещё мгновение — это не ошибка теста.
      }
    }
  });
}
