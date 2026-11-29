import 'dart:async';

import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/domain/letters_repository.dart';

class _Stored {
  _Stored(this.letter, this.body);

  Letter letter;
  final String body;
}

/// Письма в памяти для виджет-тестов. Часы можно подменить.
class FakeLettersRepository implements LettersRepository {
  FakeLettersRepository({DateTime Function()? clock})
      : clock = clock ?? DateTime.now;

  DateTime Function() clock;

  final _items = <String, _Stored>{};
  final _changes = StreamController<void>.broadcast();
  int _next = 0;

  List<Letter> get letters => [for (final s in _items.values) s.letter];

  /// Для начальных данных в тестах.
  String add({
    required String body,
    required WallTime openAt,
    String title = '',
    DateTime? openedAt,
  }) {
    final id = 'l${_next++}';
    _items[id] = _Stored(
      Letter(
        id: id,
        title: title,
        openAt: openAt,
        notificationId: 2000000000 + _next,
        openedAt: openedAt,
        createdAt: DateTime.utc(2026, 11, 1, 12),
      ),
      body,
    );
    return id;
  }

  @override
  Stream<List<Letter>> watchLetters() {
    return Stream<List<Letter>>.multi((controller) {
      controller.add(letters);
      final sub = _changes.stream.listen((_) => controller.add(letters));
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<String> create(LetterDraft draft) async {
    if (draft.isBlank) throw ArgumentError('blank');
    if (!draft.openAt.toDateTime().isAfter(clock())) {
      throw const LetterOpenTimeException();
    }
    final id = add(
      body: draft.body,
      openAt: draft.openAt,
      title: draft.title.trim(),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<Letter?> open(String id) async {
    final stored = _items[id];
    if (stored == null) return null;
    final letter = stored.letter;
    if (letter.openAt.toDateTime().isAfter(clock())) return letter;
    final opened = Letter(
      id: letter.id,
      title: letter.title,
      openAt: letter.openAt,
      notificationId: letter.notificationId,
      openedAt: letter.openedAt ?? clock().toUtc(),
      createdAt: letter.createdAt,
      body: stored.body,
    );
    stored.letter = Letter(
      id: opened.id,
      title: opened.title,
      openAt: opened.openAt,
      notificationId: opened.notificationId,
      openedAt: opened.openedAt,
      createdAt: opened.createdAt,
    );
    _changes.add(null);
    return opened;
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}
