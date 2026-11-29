import 'dart:async';

import 'package:studytrack/features/trash/domain/trash_item.dart';
import 'package:studytrack/features/trash/domain/trash_repository.dart';

/// Корзина в памяти для виджет-тестов.
class FakeTrashRepository implements TrashRepository {
  final _items = <TrashItem>[];
  final _changes = StreamController<void>.broadcast();

  /// Результат, который вернёт restore (для проверки сообщений).
  RestoreResult restoreResult = RestoreResult.restored;

  List<TrashItem> get items => List.unmodifiable(_items);

  final restored = <String>[];

  void add(TrashItem item) {
    _items.add(item);
    _changes.add(null);
  }

  @override
  Stream<List<TrashItem>> watchItems() async* {
    yield sortTrash(_items);
    await for (final _ in _changes.stream) {
      yield sortTrash(_items);
    }
  }

  @override
  Future<RestoreResult> restore(TrashKind kind, String id) async {
    restored.add('${kind.name}:$id');
    if (restoreResult == RestoreResult.restored) {
      _items.removeWhere((i) => i.kind == kind && i.id == id);
      _changes.add(null);
    }
    return restoreResult;
  }

  @override
  Future<void> deleteForever(TrashKind kind, String id) async {
    _items.removeWhere((i) => i.kind == kind && i.id == id);
    _changes.add(null);
  }

  @override
  Future<int> emptyTrash() async {
    final n = _items.length;
    _items.clear();
    _changes.add(null);
    return n;
  }
}
