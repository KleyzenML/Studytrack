import 'package:drift/drift.dart';

import 'package:studytrack/core/database/tables/common.dart';

/// «Письмо себе»: запечатанное письмо, которое открывается в заданный момент.
/// Удаляется насовсем (после подтверждения), поэтому колонки deleted_at нет.
class SealedLetters extends Table with TimestampColumns {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();

  /// Когда письмо откроется: стеновое время YYYY-MM-DDTHH:mm.
  TextColumn get openLocal => text()();

  /// Номер уведомления в Android (уникальный, из диапазона от 2 000 000 000).
  IntColumn get notificationId => integer().unique()();

  /// Когда пользователь впервые прочитал письмо (UTC, мс). null — не читал.
  IntColumn get openedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
