import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/uuid.dart';
import 'package:studytrack/features/goals/domain/achievement.dart' as domain;
import 'package:studytrack/features/goals/domain/goals_repository.dart';

class AchievementsRepositoryImpl implements AchievementsRepository {
  AchievementsRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  domain.Achievement _toDomain(Achievement row) {
    return domain.Achievement(
      id: row.id,
      title: row.title,
      description: row.description,
      achievedOn: LocalDate.parse(row.achievedOn),
      note: row.note,
      goalId: row.goalId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
    );
  }

  @override
  Stream<List<domain.Achievement>> watchAchievements() {
    final query = _db.select(_db.achievements)
      ..where((a) => a.deletedAt.isNull())
      ..orderBy([
        (a) => OrderingTerm.desc(a.achievedOn),
        (a) => OrderingTerm.desc(a.createdAt),
      ]);
    return query.watch().map((rows) => [for (final r in rows) _toDomain(r)]);
  }

  @override
  Future<domain.Achievement?> getAchievement(String id) async {
    final row = await (_db.select(_db.achievements)
          ..where((a) => a.id.equals(id) & a.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<String> save(domain.AchievementDraft draft) async {
    final title = draft.title.trim();
    if (title.isEmpty) {
      throw ArgumentError('Название достижения не может быть пустым');
    }
    final id = draft.id ?? newId();
    final now = _nowMs();
    final date = draft.achievedOn.toIso();

    final existing = await (_db.select(_db.achievements)
          ..where((a) => a.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.achievements).insert(
            AchievementsCompanion.insert(
              id: id,
              title: title,
              description: Value(draft.description.trim()),
              achievedOn: date,
              note: Value(draft.note.trim()),
              goalId: Value(draft.goalId),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.achievements)..where((a) => a.id.equals(id))).write(
        AchievementsCompanion(
          title: Value(title),
          description: Value(draft.description.trim()),
          achievedOn: Value(date),
          note: Value(draft.note.trim()),
          updatedAt: Value(now),
        ),
      );
    }
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(_db.achievements)..where((a) => a.id.equals(id)))
        .write(AchievementsCompanion(deletedAt: Value<int?>(_nowMs())));
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(_db.achievements)..where((a) => a.id.equals(id)))
        .write(const AchievementsCompanion(deletedAt: Value<int?>(null)));
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async {
    final cutoff = _clock().toUtc().subtract(olderThan).millisecondsSinceEpoch;
    return (_db.delete(_db.achievements)
          ..where((a) => a.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}
