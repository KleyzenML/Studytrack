import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/notes/data/notes_repository_impl.dart';
import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/note_query.dart';
import 'package:studytrack/features/notes/domain/notes_repository.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepositoryImpl(ref.watch(databaseProvider));
});

/// Все не удалённые заметки. Сам обновляется при любых изменениях в базе.
final allNotesProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(notesRepositoryProvider).watchNotes();
});

final noteCategoriesProvider = StreamProvider<List<NoteCategory>>((ref) {
  return ref.watch(notesRepositoryProvider).watchCategories();
});

/// Теги, которые есть хотя бы у одной заметки.
final availableTagsProvider = Provider<List<NoteTag>>((ref) {
  final notes = ref.watch(allNotesProvider).value ?? const <Note>[];
  return collectTags(notes);
});

/// Что выбрал пользователь: поиск, сортировка, категория, тег.
final noteFilterProvider = NotifierProvider<NoteFilterController, NoteFilter>(
  NoteFilterController.new,
);

class NoteFilterController extends Notifier<NoteFilter> {
  @override
  NoteFilter build() => const NoteFilter();

  void setQuery(String value) => state = state.withQuery(value);
  void setSort(NoteSortOrder value) => state = state.withSort(value);
  void setCategory(String? id) => state = state.withCategory(id);
  void setTag(String? id) => state = state.withTag(id);

  /// Сбрасывает поиск, категорию и тег (сортировку оставляет).
  void clearAll() {
    state = NoteFilter(sort: state.sort);
  }
}

/// Фильтр с поправкой: если выбранную категорию удалили или у выбранного тега
/// не осталось заметок, он считается снятым, а не показывает пустой список.
final effectiveNoteFilterProvider = Provider<NoteFilter>((ref) {
  var filter = ref.watch(noteFilterProvider);

  final categories = ref.watch(noteCategoriesProvider).value;
  if (filter.categoryId != null &&
      categories != null &&
      !categories.any((c) => c.id == filter.categoryId)) {
    filter = filter.withCategory(null);
  }

  final notesLoaded = ref.watch(allNotesProvider).hasValue;
  final tags = ref.watch(availableTagsProvider);
  if (filter.tagId != null &&
      notesLoaded &&
      !tags.any((t) => t.id == filter.tagId)) {
    filter = filter.withTag(null);
  }
  return filter;
});

/// Заметки после поиска, фильтров и сортировки.
final visibleNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final filter = ref.watch(effectiveNoteFilterProvider);
  return ref.watch(allNotesProvider).whenData(
        (notes) => applyNoteFilter(notes, filter),
      );
});
