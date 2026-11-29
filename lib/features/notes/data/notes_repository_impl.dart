import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/uuid.dart';
// Классы базы данных называются так же (Note, NoteTag), поэтому доменные
// типы подключены с приставкой domain.
import 'package:studytrack/features/notes/domain/note.dart' as domain;
import 'package:studytrack/features/notes/domain/notes_repository.dart';

/// Хранит заметки в таблицах notes, tags, note_tags и categories.
class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const _noteKind = 'note';

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  // ---------------------------------------------------------------- заметки

  @override
  Stream<List<domain.Note>> watchNotes() {
    // Одна выборка с соединением: поток обновляется при изменении любой из
    // трёх таблиц (заметки, связи, теги).
    final query = _db.select(_db.notes).join([
      leftOuterJoin(_db.noteTags, _db.noteTags.noteId.equalsExp(_db.notes.id)),
      leftOuterJoin(_db.tags, _db.tags.id.equalsExp(_db.noteTags.tagId)),
    ])
      ..where(_db.notes.deletedAt.isNull());

    return query.watch().map(_groupRows);
  }

  List<domain.Note> _groupRows(List<TypedResult> rows) {
    final rowsById = <String, Note>{};
    final tagsById = <String, List<domain.NoteTag>>{};

    for (final row in rows) {
      final note = row.readTable(_db.notes);
      rowsById[note.id] = note;
      final tags = tagsById.putIfAbsent(note.id, () => <domain.NoteTag>[]);
      final tag = row.readTableOrNull(_db.tags);
      if (tag != null) {
        tags.add(domain.NoteTag(id: tag.id, name: tag.name));
      }
    }

    return [
      for (final entry in rowsById.entries)
        _toDomain(entry.value, _sortedTags(tagsById[entry.key]!)),
    ];
  }

  List<domain.NoteTag> _sortedTags(List<domain.NoteTag> tags) {
    return [...tags]..sort((a, b) => a.name.compareTo(b.name));
  }

  domain.Note _toDomain(Note row, List<domain.NoteTag> tags) {
    return domain.Note(
      id: row.id,
      title: row.title,
      content: row.content,
      categoryId: row.categoryId,
      isPinned: row.isPinned,
      tags: tags,
      createdAt: _fromMs(row.createdAt),
      updatedAt: _fromMs(row.updatedAt),
    );
  }

  @override
  Future<domain.Note?> getNote(String id) async {
    final row = await (_db.select(_db.notes)
          ..where((n) => n.id.equals(id) & n.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;

    final tagRows = await (_db.select(_db.tags).join([
      innerJoin(_db.noteTags, _db.noteTags.tagId.equalsExp(_db.tags.id)),
    ])
          ..where(_db.noteTags.noteId.equals(id)))
        .map((result) => result.readTable(_db.tags))
        .get();

    return _toDomain(
      row,
      _sortedTags([
        for (final tag in tagRows) domain.NoteTag(id: tag.id, name: tag.name),
      ]),
    );
  }

  @override
  Future<String> save(domain.NoteDraft draft) async {
    if (draft.isBlank) {
      throw ArgumentError('Пустую заметку сохранять нельзя');
    }

    final now = _nowMs();
    final id = draft.id ?? newId();
    final tagNames = _cleanTagNames(draft.tagNames);

    await _db.transaction(() async {
      final existing = await (_db.select(_db.notes)
            ..where((n) => n.id.equals(id)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.notes).insert(
              NotesCompanion.insert(
                id: id,
                title: Value(draft.title.trim()),
                content: Value(draft.content),
                categoryId: Value(draft.categoryId),
                isPinned: Value(draft.isPinned),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
          NotesCompanion(
            title: Value(draft.title.trim()),
            content: Value(draft.content),
            categoryId: Value(draft.categoryId),
            isPinned: Value(draft.isPinned),
            updatedAt: Value(now),
          ),
        );
      }
      await _replaceTags(id, tagNames);
    });
    return id;
  }

  List<String> _cleanTagNames(List<String> raw) {
    final seen = <String>{};
    return [
      for (final name in raw.map(domain.normalizeTagName))
        if (name.isNotEmpty && seen.add(name)) name,
    ];
  }

  Future<void> _replaceTags(String noteId, List<String> names) async {
    await (_db.delete(_db.noteTags)..where((t) => t.noteId.equals(noteId)))
        .go();

    for (final name in names) {
      final existing = await (_db.select(_db.tags)
            ..where((t) => t.name.equals(name)))
          .getSingleOrNull();
      final tagId = existing?.id ?? newId();
      if (existing == null) {
        await _db
            .into(_db.tags)
            .insert(TagsCompanion.insert(id: tagId, name: name));
      }
      await _db.into(_db.noteTags).insert(
            NoteTagsCompanion.insert(noteId: noteId, tagId: tagId),
          );
    }
    await _deleteOrphanTags();
  }

  /// Тег живёт, пока им пользуется хотя бы одна заметка (в том числе
  /// удалённая, но ещё не очищенная: при восстановлении теги вернутся).
  Future<void> _deleteOrphanTags() async {
    final used = _db.selectOnly(_db.noteTags, distinct: true)
      ..addColumns([_db.noteTags.tagId]);
    await (_db.delete(_db.tags)..where((t) => t.id.isNotInQuery(used))).go();
  }

  @override
  Future<void> setPinned(String id, {required bool pinned}) async {
    await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
      NotesCompanion(isPinned: Value(pinned)),
    );
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
      NotesCompanion(deletedAt: Value<int?>(_nowMs())),
    );
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
      const NotesCompanion(deletedAt: Value<int?>(null)),
    );
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async {
    final cutoff = _clock().toUtc().subtract(olderThan).millisecondsSinceEpoch;
    return _db.transaction(() async {
      final removed = await (_db.delete(_db.notes)
            ..where((n) => n.deletedAt.isSmallerThanValue(cutoff)))
          .go();
      await _deleteOrphanTags();
      return removed;
    });
  }

  // -------------------------------------------------------------- категории

  @override
  Stream<List<domain.NoteCategory>> watchCategories() {
    final query = _db.select(_db.categories)
      ..where((c) => c.kind.equals(_noteKind))
      ..orderBy([
        (c) => OrderingTerm.asc(c.sortOrder),
        (c) => OrderingTerm.asc(c.name),
      ]);
    return query.watch().map(
          (rows) => [
            for (final row in rows)
              domain.NoteCategory(id: row.id, name: row.name),
          ],
        );
  }

  Future<List<Category>> _noteCategories() {
    return (_db.select(_db.categories)
          ..where((c) => c.kind.equals(_noteKind)))
        .get();
  }

  @override
  Future<domain.NoteCategory> createCategory(String name) async {
    final clean = domain.normalizeCategoryName(name);
    if (clean.isEmpty) {
      throw ArgumentError('Название категории не может быть пустым');
    }

    final all = await _noteCategories();
    final folded = domain.foldForSearch(clean);
    for (final category in all) {
      if (domain.foldForSearch(category.name) == folded) {
        return domain.NoteCategory(id: category.id, name: category.name);
      }
    }

    final nextOrder =
        all.fold<int>(-1, (maxOrder, c) => math.max(maxOrder, c.sortOrder)) + 1;
    final id = newId();
    await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            kind: _noteKind,
            name: clean,
            sortOrder: Value(nextOrder),
          ),
        );
    return domain.NoteCategory(id: id, name: clean);
  }

  @override
  Future<bool> renameCategory(String id, String name) async {
    final clean = domain.normalizeCategoryName(name);
    if (clean.isEmpty) return false;

    final all = await _noteCategories();
    final folded = domain.foldForSearch(clean);
    final taken = all.any(
      (c) => c.id != id && domain.foldForSearch(c.name) == folded,
    );
    if (taken) return false;

    await (_db.update(_db.categories)
          ..where((c) => c.id.equals(id) & c.kind.equals(_noteKind)))
        .write(CategoriesCompanion(name: Value(clean)));
    return true;
  }

  @override
  Future<void> deleteCategory(String id) async {
    // Внешний ключ ON DELETE SET NULL: заметки остаются без категории.
    await (_db.delete(_db.categories)
          ..where((c) => c.id.equals(id) & c.kind.equals(_noteKind)))
        .go();
  }
}
