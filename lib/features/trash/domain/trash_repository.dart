import 'package:studytrack/features/trash/domain/trash_item.dart';

abstract interface class TrashRepository {
  /// Всё удалённое, сначала недавнее.
  Stream<List<TrashItem>> watchItems();

  Future<RestoreResult> restore(TrashKind kind, String id);

  /// Стирает запись из корзины насовсем. Записи вне корзины не трогает.
  Future<void> deleteForever(TrashKind kind, String id);

  /// Стирает всё, что в корзине. Возвращает, сколько записей стёрто.
  Future<int> emptyTrash();
}
