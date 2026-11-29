import 'dart:async';

import 'package:drift/drift.dart';

/// Поток, который пересчитывается при любом изменении перечисленных таблиц.
/// Нужен для сводок, собранных из нескольких таблиц сразу.
Stream<T> watchComputed<T>(
  GeneratedDatabase db,
  Iterable<ResultSetImplementation<dynamic, dynamic>> tables,
  Future<T> Function() load,
) {
  final updates = db.tableUpdates(TableUpdateQuery.onAllTables(tables));

  late final StreamController<T> controller;
  StreamSubscription<Set<TableUpdate>>? subscription;
  var generation = 0;

  Future<void> push() async {
    final mine = ++generation;
    try {
      final value = await load();
      // Устаревший ответ (пришёл позже более свежего запроса) отбрасываем.
      if (mine == generation && !controller.isClosed) controller.add(value);
    } catch (error, stack) {
      if (!controller.isClosed) controller.addError(error, stack);
    }
  }

  controller = StreamController<T>(
    onListen: () {
      subscription = updates.listen((_) => unawaited(push()));
      unawaited(push());
    },
    onCancel: () async {
      await subscription?.cancel();
      await controller.close();
    },
  );
  return controller.stream;
}
