import 'dart:async';

import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/features/trash/domain/trash_item.dart';
import 'package:studytrack/features/trash/domain/trash_repository.dart';

/// Корзина читает общие таблицы базы напрямую: это единственное место,
/// которое видит удалённое сразу из пяти разделов.
class TrashRepositoryImpl implements TrashRepository {
  TrashRepositoryImpl(this._db);

  final AppDatabase _db;

  /// Код структурированной записи дневника (как в таблице journal_entries).
  static const String _structuredMode = 'structured';

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  @override
  Stream<List<TrashItem>> watchItems() {
    final updates = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.notes,
        _db.tasks,
        _db.journalEntries,
        _db.goals,
        _db.achievements,
      ]),
    );

    late final StreamController<List<TrashItem>> controller;
    StreamSubscription<Set<TableUpdate>>? subscription;
    var generation = 0;

    Future<void> push() async {
      final mine = ++generation;
      try {
        final items = await _load();
        // Устаревший ответ (пришёл позже более свежего запроса) отбрасываем.
        if (mine == generation && !controller.isClosed) controller.add(items);
      } catch (error, stack) {
        if (!controller.isClosed) controller.addError(error, stack);
      }
    }

    controller = StreamController<List<TrashItem>>(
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

  Future<List<TrashItem>> _load() async {
    final items = <TrashItem>[];

    final notes = await (_db.select(_db.notes)
          ..where((n) => n.deletedAt.isNotNull()))
        .get();
    for (final row in notes) {
      items.add(
        TrashItem(
          kind: TrashKind.note,
          id: row.id,
          title: trashTitle(row.title, row.content),
          deletedAt: _fromMs(row.deletedAt!),
        ),
      );
    }

    final tasks = await (_db.select(_db.tasks)
          ..where((t) => t.deletedAt.isNotNull()))
        .get();
    for (final row in tasks) {
      items.add(
        TrashItem(
          kind: TrashKind.task,
          id: row.id,
          title: trashTitle(row.title, null),
          deletedAt: _fromMs(row.deletedAt!),
        ),
      );
    }

    final entries = await (_db.select(_db.journalEntries)
          ..where((e) => e.deletedAt.isNotNull()))
        .get();
    for (final row in entries) {
      items.add(
        TrashItem(
          kind: TrashKind.journal,
          id: row.id,
          title: trashTitle(row.title, row.body),
          deletedAt: _fromMs(row.deletedAt!),
        ),
      );
    }

    final goals = await (_db.select(_db.goals)
          ..where((g) => g.deletedAt.isNotNull()))
        .get();
    for (final row in goals) {
      items.add(
        TrashItem(
          kind: TrashKind.goal,
          id: row.id,
          title: trashTitle(row.title, null),
          deletedAt: _fromMs(row.deletedAt!),
        ),
      );
    }

    final achievements = await (_db.select(_db.achievements)
          ..where((a) => a.deletedAt.isNotNull()))
        .get();
    for (final row in achievements) {
      items.add(
        TrashItem(
          kind: TrashKind.achievement,
          id: row.id,
          title: trashTitle(row.title, null),
          deletedAt: _fromMs(row.deletedAt!),
        ),
      );
    }

    return sortTrash(items);
  }

  // ------------------------------------------------------------ восстановить

  @override
  Future<RestoreResult> restore(TrashKind kind, String id) {
    return _db.transaction(() async {
      switch (kind) {
        case TrashKind.note:
          final n = await (_db.update(_db.notes)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .write(const NotesCompanion(deletedAt: Value<int?>(null)));
          return n == 0 ? RestoreResult.notFound : RestoreResult.restored;

        case TrashKind.task:
          final row = await (_db.select(_db.tasks)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNotNull()))
              .getSingleOrNull();
          if (row == null) return RestoreResult.notFound;
          final parentId = row.parentId;
          if (parentId != null) {
            final parent = await (_db.select(_db.tasks)
                  ..where((t) => t.id.equals(parentId)))
                .getSingleOrNull();
            if (parent == null || parent.deletedAt != null) {
              return RestoreResult.parentDeleted;
            }
          }
          await (_db.update(_db.tasks)..where((t) => t.id.equals(id)))
              .write(const TasksCompanion(deletedAt: Value<int?>(null)));
          return RestoreResult.restored;

        case TrashKind.journal:
          final row = await (_db.select(_db.journalEntries)
                ..where((e) => e.id.equals(id) & e.deletedAt.isNotNull()))
              .getSingleOrNull();
          if (row == null) return RestoreResult.notFound;
          if (row.mode == _structuredMode) {
            final other = await (_db.select(_db.journalEntries)
                  ..where(
                    (e) =>
                        e.mode.equals(_structuredMode) &
                        e.entryDate.equals(row.entryDate) &
                        e.id.equals(id).not() &
                        e.deletedAt.isNull(),
                  )
                  ..limit(1))
                .getSingleOrNull();
            if (other != null) return RestoreResult.structuredDayTaken;
          }
          await (_db.update(_db.journalEntries)..where((e) => e.id.equals(id)))
              .write(const JournalEntriesCompanion(deletedAt: Value<int?>(null)));
          return RestoreResult.restored;

        case TrashKind.goal:
          final n = await (_db.update(_db.goals)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .write(const GoalsCompanion(deletedAt: Value<int?>(null)));
          return n == 0 ? RestoreResult.notFound : RestoreResult.restored;

        case TrashKind.achievement:
          final n = await (_db.update(_db.achievements)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .write(const AchievementsCompanion(deletedAt: Value<int?>(null)));
          return n == 0 ? RestoreResult.notFound : RestoreResult.restored;
      }
    });
  }

  // ---------------------------------------------------------------- стереть

  @override
  Future<void> deleteForever(TrashKind kind, String id) {
    return _db.transaction(() async {
      switch (kind) {
        case TrashKind.note:
          await (_db.delete(_db.notes)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .go();
          await _deleteOrphanTags();
        case TrashKind.task:
          await (_db.delete(_db.tasks)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .go();
        case TrashKind.journal:
          await (_db.delete(_db.journalEntries)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .go();
        case TrashKind.goal:
          await (_db.delete(_db.goals)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .go();
        case TrashKind.achievement:
          await (_db.delete(_db.achievements)
                ..where((r) => r.id.equals(id) & r.deletedAt.isNotNull()))
              .go();
      }
    });
  }

  @override
  Future<int> emptyTrash() {
    return _db.transaction(() async {
      var total = 0;
      total += await (_db.delete(_db.notes)
            ..where((r) => r.deletedAt.isNotNull()))
          .go();
      await _deleteOrphanTags();
      total += await (_db.delete(_db.tasks)
            ..where((r) => r.deletedAt.isNotNull()))
          .go();
      total += await (_db.delete(_db.journalEntries)
            ..where((r) => r.deletedAt.isNotNull()))
          .go();
      total += await (_db.delete(_db.goals)
            ..where((r) => r.deletedAt.isNotNull()))
          .go();
      total += await (_db.delete(_db.achievements)
            ..where((r) => r.deletedAt.isNotNull()))
          .go();
      return total;
    });
  }

  /// Тег живёт, пока им пользуется хоть одна заметка.
  Future<void> _deleteOrphanTags() async {
    final used = _db.selectOnly(_db.noteTags, distinct: true)
      ..addColumns([_db.noteTags.tagId]);
    await (_db.delete(_db.tags)..where((t) => t.id.isNotInQuery(used))).go();
  }
}
