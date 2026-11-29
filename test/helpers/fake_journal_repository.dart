import 'dart:async';

import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_repository.dart';

/// Дневник в памяти для виджет-тестов.
class FakeJournalRepository implements JournalRepository {
  FakeJournalRepository({List<JournalEntry> entries = const []}) {
    for (final entry in entries) {
      _entries[entry.id] = entry;
    }
  }

  final _entries = <String, JournalEntry>{};
  final _deleted = <String>{};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  int saveCalls = 0;

  List<JournalEntry> get visibleEntries => [
        for (final entry in _entries.values)
          if (!_deleted.contains(entry.id)) entry,
      ];

  void _notify() => _changes.add(null);

  @override
  Stream<List<JournalEntry>> watchEntries() {
    return Stream<List<JournalEntry>>.multi((controller) {
      controller.add(visibleEntries);
      final subscription =
          _changes.stream.listen((_) => controller.add(visibleEntries));
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<JournalEntry?> getEntry(String id) async {
    if (_deleted.contains(id)) return null;
    return _entries[id];
  }

  String? _otherStructured(JournalDraft draft, String id) {
    for (final entry in visibleEntries) {
      if (entry.isStructured &&
          entry.id != id &&
          entry.date == draft.when.date) {
        return entry.id;
      }
    }
    return null;
  }

  @override
  Future<String> save(JournalDraft draft) async {
    if (draft.isBlank) throw ArgumentError('blank');
    saveCalls++;
    final id = draft.id ?? 'j${_nextId++}';
    if (draft.mode == JournalMode.structured) {
      final other = _otherStructured(draft, id);
      if (other != null) throw StructuredEntryExistsException(other);
    }
    final now = DateTime.utc(2026, 11, 20, 12);
    final old = _entries[id];
    _entries[id] = JournalEntry(
      id: id,
      mode: draft.mode,
      title: draft.mode == JournalMode.free ? draft.title.trim() : '',
      body: draft.mode == JournalMode.free ? draft.body : '',
      when: draft.when,
      answers: draft.mode == JournalMode.structured ? draft.cleanAnswers : [],
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    _notify();
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _notify();
  }

  @override
  Future<bool> restore(String id) async {
    final entry = _entries[id];
    if (entry == null) return false;
    if (entry.isStructured) {
      for (final other in visibleEntries) {
        if (other.isStructured && other.id != id && other.date == entry.date) {
          return false;
        }
      }
    }
    _deleted.remove(id);
    _notify();
    return true;
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async => 0;
}
