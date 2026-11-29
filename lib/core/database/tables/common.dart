import 'package:drift/drift.dart';

/// Даты создания и обновления: UTC, миллисекунды с 1970-01-01.
mixin TimestampColumns on Table {
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// Мягкое удаление: запись скрыта, но хранится до окончательной очистки
/// (по решению владельца проекта — 30 дней).
mixin SoftDeleteColumn on Table {
  IntColumn get deletedAt => integer().nullable()();
}
