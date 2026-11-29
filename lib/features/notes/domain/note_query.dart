import 'package:studytrack/features/notes/domain/note.dart';

enum NoteSortOrder { updated, created }

/// Поиск, фильтры и сортировка списка заметок.
class NoteFilter {
  const NoteFilter({
    this.query = '',
    this.sort = NoteSortOrder.updated,
    this.categoryId,
    this.tagId,
  });

  final String query;
  final NoteSortOrder sort;
  final String? categoryId;
  final String? tagId;

  bool get hasQuery => query.trim().isNotEmpty;

  /// Выбрана ли категория или тег (поиск и сортировка сюда не входят).
  bool get isActive => categoryId != null || tagId != null;

  NoteFilter withQuery(String value) => NoteFilter(
        query: value,
        sort: sort,
        categoryId: categoryId,
        tagId: tagId,
      );

  NoteFilter withSort(NoteSortOrder value) => NoteFilter(
        query: query,
        sort: value,
        categoryId: categoryId,
        tagId: tagId,
      );

  NoteFilter withCategory(String? value) => NoteFilter(
        query: query,
        sort: sort,
        categoryId: value,
        tagId: tagId,
      );

  NoteFilter withTag(String? value) => NoteFilter(
        query: query,
        sort: sort,
        categoryId: categoryId,
        tagId: value,
      );
}

/// Применяет фильтр: закреплённые заметки всегда сверху, дальше по выбранной
/// дате (новые выше). Поиск: каждое слово запроса должно встретиться в
/// заголовке, тексте или тегах.
List<Note> applyNoteFilter(Iterable<Note> notes, NoteFilter filter) {
  final words = foldForSearch(filter.query)
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  bool matches(Note note) {
    if (filter.categoryId != null && note.categoryId != filter.categoryId) {
      return false;
    }
    if (filter.tagId != null &&
        !note.tags.any((tag) => tag.id == filter.tagId)) {
      return false;
    }
    if (words.isEmpty) return true;
    final haystack = foldForSearch(
      '${note.title}\n${note.content}\n${note.tags.map((t) => t.name).join(' ')}',
    );
    return words.every(haystack.contains);
  }

  final result = notes.where(matches).toList();

  DateTime dateOf(Note note) =>
      filter.sort == NoteSortOrder.created ? note.createdAt : note.updatedAt;

  result.sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    final byDate = dateOf(b).compareTo(dateOf(a));
    if (byDate != 0) return byDate;
    final byCreated = b.createdAt.compareTo(a.createdAt);
    if (byCreated != 0) return byCreated;
    return a.id.compareTo(b.id);
  });
  return result;
}

/// Все теги, которые встречаются в заметках, без повторов, по алфавиту.
List<NoteTag> collectTags(Iterable<Note> notes) {
  final byId = <String, NoteTag>{};
  for (final note in notes) {
    for (final tag in note.tags) {
      byId[tag.id] = tag;
    }
  }
  final tags = byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  return tags;
}
