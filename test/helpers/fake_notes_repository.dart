import 'dart:async';

import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/notes_repository.dart';

/// Заметки в памяти для виджет-тестов: настоящая база там не нужна.
class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({
    List<Note> notes = const [],
    List<NoteCategory> categories = const [],
  }) {
    for (final note in notes) {
      _notes[note.id] = note;
    }
    _categories.addAll(categories);
  }

  final _notes = <String, Note>{};
  final _deleted = <String>{};
  final _categories = <NoteCategory>[];
  final _changes = StreamController<void>.broadcast();

  int _clock = 0;
  int _nextId = 0;

  /// Сколько раз вызывали save — чтобы ловить лишние и двойные сохранения.
  int saveCalls = 0;

  /// Заметки, которые сейчас видит пользователь (не удалённые).
  List<Note> get visibleNotes => [
        for (final note in _notes.values)
          if (!_deleted.contains(note.id)) note,
      ];

  DateTime _tick() => DateTime.utc(2026, 11, 15, 12).add(
        Duration(minutes: _clock++),
      );

  void _notify() => _changes.add(null);

  @override
  Stream<List<Note>> watchNotes() {
    return Stream<List<Note>>.multi((controller) {
      controller.add(visibleNotes);
      final subscription = _changes.stream.listen(
        (_) => controller.add(visibleNotes),
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<Note?> getNote(String id) async {
    if (_deleted.contains(id)) return null;
    return _notes[id];
  }

  @override
  Future<String> save(NoteDraft draft) async {
    if (draft.isBlank) throw ArgumentError('blank');
    saveCalls++;

    final now = _tick();
    final id = draft.id ?? 'note-${++_nextId}';
    final existing = _notes[id];
    final tagNames = <String>{
      for (final name in draft.tagNames)
        if (normalizeTagName(name).isNotEmpty) normalizeTagName(name),
    };

    _notes[id] = Note(
      id: id,
      title: draft.title.trim(),
      content: draft.content,
      categoryId: draft.categoryId,
      isPinned: draft.isPinned,
      tags: [for (final name in tagNames) NoteTag(id: 'tag-$name', name: name)],
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _notify();
    return id;
  }

  @override
  Future<void> setPinned(String id, {required bool pinned}) async {
    final note = _notes[id];
    if (note == null) return;
    _notes[id] = Note(
      id: note.id,
      title: note.title,
      content: note.content,
      categoryId: note.categoryId,
      isPinned: pinned,
      tags: note.tags,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
    );
    _notify();
  }

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    _deleted.remove(id);
    _notify();
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async => 0;

  @override
  Stream<List<NoteCategory>> watchCategories() {
    return Stream<List<NoteCategory>>.multi((controller) {
      controller.add(List.of(_categories));
      final subscription = _changes.stream.listen(
        (_) => controller.add(List.of(_categories)),
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<NoteCategory> createCategory(String name) async {
    final clean = normalizeCategoryName(name);
    for (final category in _categories) {
      if (foldForSearch(category.name) == foldForSearch(clean)) return category;
    }
    final category = NoteCategory(id: 'cat-${_categories.length + 1}', name: clean);
    _categories.add(category);
    _notify();
    return category;
  }

  @override
  Future<bool> renameCategory(String id, String name) async {
    final clean = normalizeCategoryName(name);
    if (clean.isEmpty) return false;
    final index = _categories.indexWhere((c) => c.id == id);
    if (index < 0) return false;
    _categories[index] = NoteCategory(id: id, name: clean);
    _notify();
    return true;
  }

  @override
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    _notify();
  }
}
