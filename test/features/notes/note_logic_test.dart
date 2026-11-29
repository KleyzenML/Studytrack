import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/note_query.dart';

Note makeNote(
  String id, {
  String title = '',
  String content = '',
  String? categoryId,
  bool pinned = false,
  List<NoteTag> tags = const [],
  DateTime? created,
  DateTime? updated,
}) {
  final base = DateTime.utc(2026, 11, 1);
  return Note(
    id: id,
    title: title,
    content: content,
    categoryId: categoryId,
    isPinned: pinned,
    tags: tags,
    createdAt: created ?? base,
    updatedAt: updated ?? created ?? base,
  );
}

void main() {
  group('normalizeTagName', () {
    test('убирает #, пробелы и приводит к нижнему регистру', () {
      expect(normalizeTagName('  #Идеи '), 'идеи');
      expect(normalizeTagName('##Work   Plan'), 'work plan');
    });

    test('пустой ввод даёт пустую строку', () {
      expect(normalizeTagName('   '), '');
      expect(normalizeTagName('#'), '');
    });

    test('длина ограничена', () {
      expect(normalizeTagName('а' * 100).length, kMaxTagLength);
    });
  });

  group('normalizeCategoryName', () {
    test('схлопывает пробелы и обрезает', () {
      expect(normalizeCategoryName('  Личное   дело '), 'Личное дело');
      expect(normalizeCategoryName('а' * 100).length, kMaxCategoryNameLength);
    });
  });

  group('NoteDraft', () {
    test('пустой, если нет ни заголовка, ни текста', () {
      expect(const NoteDraft().isBlank, isTrue);
      expect(const NoteDraft(title: '  ', content: '\n \t').isBlank, isTrue);
    });

    test('теги без текста не делают заметку непустой', () {
      expect(const NoteDraft(tagNames: ['работа']).isBlank, isTrue);
    });

    test('непустой, если есть заголовок или текст', () {
      expect(const NoteDraft(title: 'a').isBlank, isFalse);
      expect(const NoteDraft(content: 'a').isBlank, isFalse);
    });

    test('равенство учитывает все поля, включая теги', () {
      const a = NoteDraft(title: 'a', tagNames: ['x', 'y']);
      const same = NoteDraft(title: 'a', tagNames: ['x', 'y']);
      const otherTags = NoteDraft(title: 'a', tagNames: ['x']);

      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(a == otherTags, isFalse);
      expect(a.withId('1') == a, isFalse);
    });
  });

  group('заголовок и фрагмент', () {
    test('если есть название — оно заголовок, текст — фрагмент', () {
      final note = makeNote('1', title: ' План ', content: 'Купить\nхлеб');
      expect(note.headline, 'План');
      expect(note.snippet, 'Купить хлеб');
    });

    test('без названия заголовок — первая строка текста', () {
      final note = makeNote('1', content: '\n  Первая строка\nвторая\nтретья');
      expect(note.headline, 'Первая строка');
      expect(note.snippet, 'вторая третья');
    });

    test('совсем пустая заметка', () {
      final note = makeNote('1');
      expect(note.headline, '');
      expect(note.snippet, '');
    });
  });

  group('поиск', () {
    final notes = [
      makeNote('1', title: 'Рецепт борща', content: 'Свёкла и капуста'),
      makeNote('2', title: 'Работа', content: 'Созвон в ЧЕТВЕРГ'),
      makeNote(
        '3',
        title: 'Список',
        content: 'молоко',
        tags: const [NoteTag(id: 't1', name: 'магазин')],
      ),
    ];

    List<String> ids(String query) =>
        applyNoteFilter(notes, NoteFilter(query: query)).map((n) => n.id).toList()
          ..sort();

    test('игнорирует регистр кириллицы', () {
      expect(ids('борща'), ['1']);
      expect(ids('БОРЩА'), ['1']);
      expect(ids('четверг'), ['2']);
    });

    test('«ё» и «е» считаются одной буквой', () {
      expect(ids('свекла'), ['1']);
      expect(ids('свёкла'), ['1']);
    });

    test('ищет по тексту и по тегам', () {
      expect(ids('капуста'), ['1']);
      expect(ids('магазин'), ['3']);
    });

    test('несколько слов: должны встретиться все', () {
      expect(ids('рецепт капуста'), ['1']);
      expect(ids('рецепт молоко'), isEmpty);
    });

    test('пустой запрос возвращает всё', () {
      expect(ids(''), ['1', '2', '3']);
      expect(ids('   '), ['1', '2', '3']);
    });
  });

  group('фильтры', () {
    final notes = [
      makeNote(
        'a',
        categoryId: 'work',
        tags: const [NoteTag(id: 't1', name: 'срочно')],
      ),
      makeNote('b', categoryId: 'work'),
      makeNote('c', categoryId: 'home', tags: const [NoteTag(id: 't1', name: 'срочно')]),
    ];

    List<String> ids(NoteFilter filter) =>
        (applyNoteFilter(notes, filter).map((n) => n.id).toList())..sort();

    test('по категории', () {
      expect(ids(const NoteFilter(categoryId: 'work')), ['a', 'b']);
    });

    test('по тегу', () {
      expect(ids(const NoteFilter(tagId: 't1')), ['a', 'c']);
    });

    test('категория и тег вместе', () {
      expect(ids(const NoteFilter(categoryId: 'work', tagId: 't1')), ['a']);
    });

    test('isActive и hasQuery', () {
      expect(const NoteFilter().isActive, isFalse);
      expect(const NoteFilter(categoryId: 'x').isActive, isTrue);
      expect(const NoteFilter(query: ' ').hasQuery, isFalse);
      expect(const NoteFilter(query: 'a').hasQuery, isTrue);
    });
  });

  group('сортировка', () {
    final notes = [
      makeNote(
        'old-edited-recently',
        created: DateTime.utc(2026, 1, 1),
        updated: DateTime.utc(2026, 11, 10),
      ),
      makeNote(
        'new-never-edited',
        created: DateTime.utc(2026, 11, 5),
      ),
      makeNote(
        'pinned-old',
        pinned: true,
        created: DateTime.utc(2025, 1, 1),
      ),
    ];

    List<String> order(NoteSortOrder sort) =>
        applyNoteFilter(notes, NoteFilter(sort: sort)).map((n) => n.id).toList();

    test('по изменению: закреплённая сверху, дальше новые выше', () {
      expect(
        order(NoteSortOrder.updated),
        ['pinned-old', 'old-edited-recently', 'new-never-edited'],
      );
    });

    test('по созданию: закреплённая сверху, дальше новые выше', () {
      expect(
        order(NoteSortOrder.created),
        ['pinned-old', 'new-never-edited', 'old-edited-recently'],
      );
    });

    test('порядок стабилен при одинаковых датах', () {
      final same = [makeNote('b'), makeNote('a'), makeNote('c')];
      expect(
        applyNoteFilter(same, const NoteFilter()).map((n) => n.id).toList(),
        ['a', 'b', 'c'],
      );
    });
  });

  test('collectTags: без повторов и по алфавиту', () {
    final notes = [
      makeNote('1', tags: const [NoteTag(id: 'b', name: 'яблоко'), NoteTag(id: 'a', name: 'арбуз')]),
      makeNote('2', tags: const [NoteTag(id: 'b', name: 'яблоко')]),
    ];
    expect(collectTags(notes).map((t) => t.name).toList(), ['арбуз', 'яблоко']);
  });
}
