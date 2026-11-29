import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/database/seeds/builtin_trackers.dart';
import 'package:studytrack/core/database/watch_computed.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/uuid.dart';
// Классы базы называются так же (Tracker), поэтому доменные типы
// подключены с приставкой domain.
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/analytics_repository.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart' as domain;
import 'package:studytrack/features/analytics/domain/weekly_review.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  // Значения из таблиц дневника (журнал не импортируется: общие таблицы).
  static const String _structuredMode = 'structured';
  static const String _feelKey = 'feel';
  static const String _energyKey = 'energy';
  static const String _proudKey = 'proud_of';
  static const String _improveKey = 'improve';

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  domain.Tracker _tracker(Tracker row) {
    return domain.Tracker(
      id: row.id,
      key: row.key,
      name: row.name,
      type: domain.TrackerType.fromCode(row.valueType),
      unit: row.unit,
      minValue: row.minValue,
      maxValue: row.maxValue,
      isBuiltin: row.isBuiltin,
      isActive: row.isActive,
      sortOrder: row.sortOrder,
    );
  }

  domain.TrackerEntry _entry(AnalyticsEntry row) {
    return domain.TrackerEntry(
      id: row.id,
      trackerId: row.trackerId,
      date: LocalDate.parse(row.entryDate),
      value: row.value,
      note: row.note,
    );
  }

  // ------------------------------------------------------------- показатели

  @override
  Stream<List<domain.Tracker>> watchTrackers() {
    final query = _db.select(_db.trackers)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch().map((rows) => [for (final r in rows) _tracker(r)]);
  }

  @override
  Future<void> setActive(String id, {required bool active}) async {
    await (_db.update(_db.trackers)..where((t) => t.id.equals(id))).write(
      TrackersCompanion(isActive: Value(active), updatedAt: Value(_nowMs())),
    );
  }

  @override
  Future<String> createTracker(domain.TrackerDraft draft) {
    final error = draft.validate();
    if (error != null) throw ArgumentError('Неверный показатель: $error');
    return _db.transaction(() async {
      final rows = await _db.select(_db.trackers).get();
      final nextOrder =
          rows.fold<int>(-1, (m, r) => r.sortOrder > m ? r.sortOrder : m) + 1;
      final now = _nowMs();
      final id = newId();
      final isDuration = draft.type == domain.TrackerType.duration;
      await _db.into(_db.trackers).insert(
            TrackersCompanion.insert(
              id: id,
              name: domain.TrackerDraft.cleanName(draft.name),
              valueType: draft.type.code,
              unit: Value(isDuration ? 'min' : draft.cleanUnit()),
              minValue: Value(_limit(draft, draft.minValue)),
              maxValue: Value(_limit(draft, draft.maxValue)),
              isBuiltin: const Value(false),
              isActive: const Value(true),
              sortOrder: Value(nextOrder),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return id;
    });
  }

  /// У «да/нет» границ нет; у остальных — как ввёл пользователь.
  double? _limit(domain.TrackerDraft draft, double? value) {
    return draft.type == domain.TrackerType.boolean ? null : value;
  }

  @override
  Future<void> updateTracker(String id, domain.TrackerDraft draft) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.trackers)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return;
      if (row.isBuiltin) {
        throw ArgumentError('Встроенный показатель изменить нельзя');
      }
      // Тип не меняется: иначе старые значения потеряли бы смысл.
      final checked = domain.TrackerDraft(
        name: draft.name,
        type: domain.TrackerType.fromCode(row.valueType),
        unit: draft.unit,
        minValue: draft.minValue,
        maxValue: draft.maxValue,
      );
      final error = checked.validate();
      if (error != null) throw ArgumentError('Неверный показатель: $error');
      final isDuration = checked.type == domain.TrackerType.duration;
      await (_db.update(_db.trackers)..where((t) => t.id.equals(id))).write(
        TrackersCompanion(
          name: Value(domain.TrackerDraft.cleanName(checked.name)),
          unit: Value(isDuration ? 'min' : checked.cleanUnit()),
          minValue: Value(_limit(checked, checked.minValue)),
          maxValue: Value(_limit(checked, checked.maxValue)),
          updatedAt: Value(_nowMs()),
        ),
      );
    });
  }

  @override
  Future<void> deleteTracker(String id) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.trackers)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return;
      if (row.isBuiltin) {
        throw ArgumentError('Встроенный показатель удалить нельзя');
      }
      // История удаляется каскадом (внешний ключ ON DELETE CASCADE).
      await (_db.delete(_db.trackers)..where((t) => t.id.equals(id))).go();
    });
  }

  @override
  Future<void> ensureBuiltinTrackers() async {
    await _db.transaction(() async {
      final existing = await _db.select(_db.trackers).get();
      final keys = {for (final r in existing) r.key};
      final now = _nowMs();
      for (final (index, def) in builtinTrackerDefs.indexed) {
        if (keys.contains(def.key)) continue;
        await _db.into(_db.trackers).insert(
              TrackersCompanion.insert(
                id: 'builtin_${def.key}',
                key: Value(def.key),
                name: def.name,
                valueType: def.valueType,
                unit: Value(def.unit),
                minValue: Value(def.minValue),
                maxValue: Value(def.maxValue),
                isBuiltin: const Value(true),
                isActive: const Value(false),
                sortOrder: Value(index),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  // --------------------------------------------------------------- значения

  @override
  Stream<List<domain.TrackerEntry>> watchEntries(String trackerId) {
    final query = _db.select(_db.analyticsEntries)
      ..where((e) => e.trackerId.equals(trackerId))
      ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]);
    return query.watch().map((rows) => [for (final r in rows) _entry(r)]);
  }

  @override
  Stream<List<domain.TrackerEntry>> watchEntriesIn(DateRange range) {
    final query = _db.select(_db.analyticsEntries)
      ..where(
        (e) => e.entryDate.isBetweenValues(
          range.start.toIso(),
          range.end.toIso(),
        ),
      )
      ..orderBy([(e) => OrderingTerm.asc(e.entryDate)]);
    return query.watch().map((rows) => [for (final r in rows) _entry(r)]);
  }

  @override
  Future<void> setEntry(
    String trackerId,
    LocalDate date,
    double value, {
    String? note,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.trackers)
            ..where((t) => t.id.equals(trackerId)))
          .getSingleOrNull();
      if (row == null) throw ArgumentError('Показателя нет: $trackerId');
      if (!domain.isValidEntryValue(_tracker(row), value)) {
        throw ArgumentError('Значение вне границ: $value');
      }
      final cleanNote = note?.trim();
      final storedNote =
          (cleanNote == null || cleanNote.isEmpty) ? null : cleanNote;
      final now = _nowMs();
      final existing = await (_db.select(_db.analyticsEntries)
            ..where(
              (e) =>
                  e.trackerId.equals(trackerId) &
                  e.entryDate.equals(date.toIso()),
            ))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.analyticsEntries).insert(
              AnalyticsEntriesCompanion.insert(
                id: newId(),
                trackerId: trackerId,
                entryDate: date.toIso(),
                value: value,
                note: Value(storedNote),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(_db.analyticsEntries)
              ..where((e) => e.id.equals(existing.id)))
            .write(
          AnalyticsEntriesCompanion(
            value: Value(value),
            note: Value(storedNote),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }

  @override
  Future<void> deleteEntry(String trackerId, LocalDate date) async {
    await (_db.delete(_db.analyticsEntries)
          ..where(
            (e) =>
                e.trackerId.equals(trackerId) & e.entryDate.equals(date.toIso()),
          ))
        .go();
  }

  // --------------------------------------------------------------- подсказки

  @override
  Stream<Map<String, double>> watchJournalSuggestions(LocalDate date) {
    return watchComputed(
      _db,
      [_db.journalEntries, _db.journalAnswers],
      () async {
        final entry = await (_db.select(_db.journalEntries)
              ..where(
                (e) =>
                    e.mode.equals(_structuredMode) &
                    e.entryDate.equals(date.toIso()) &
                    e.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
        if (entry == null) return const <String, double>{};
        final answers = await (_db.select(_db.journalAnswers)
              ..where((a) => a.entryId.equals(entry.id)))
            .get();
        final result = <String, double>{};
        for (final answer in answers) {
          final scale = answer.scaleValue;
          if (scale == null) continue;
          if (answer.questionKey == _feelKey) result['mood'] = scale.toDouble();
          if (answer.questionKey == _energyKey) {
            result['energy'] = scale.toDouble();
          }
        }
        return result;
      },
    );
  }

  // ---------------------------------------------------------- недельный обзор

  @override
  Stream<WeeklyReview> watchWeeklyReview(DateRange range) {
    return watchComputed(
      _db,
      [
        _db.trackers,
        _db.analyticsEntries,
        _db.tasks,
        _db.goals,
        _db.goalMilestones,
        _db.achievements,
        _db.journalEntries,
        _db.journalAnswers,
      ],
      () => _loadReview(range),
    );
  }

  Future<WeeklyReview> _loadReview(DateRange range) async {
    // Моменты времени — UTC, дни — строки YYYY-MM-DD; границы дня — по
    // местному времени устройства.
    final startMs = range.start.toDateTime().toUtc().millisecondsSinceEpoch;
    final endMs =
        range.end.addDays(1).toDateTime().toUtc().millisecondsSinceEpoch;
    final startIso = range.start.toIso();
    final endIso = range.end.toIso();

    final trackerRows = await (_db.select(_db.trackers)
          ..where((t) => t.isActive.equals(true)))
        .get();
    final entryRows = await (_db.select(_db.analyticsEntries)
          ..where((e) => e.entryDate.isBetweenValues(startIso, endIso)))
        .get();
    final summaries = summarizeTrackers(
      [for (final r in trackerRows) _tracker(r)],
      [for (final r in entryRows) _entry(r)],
      range,
    );

    final taskRows = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.status.equals('done') &
                t.parentId.isNull() &
                t.deletedAt.isNull() &
                t.completedAt.isBiggerOrEqualValue(startMs) &
                t.completedAt.isSmallerThanValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.completedAt)]))
        .get();

    final milestoneQuery = _db.select(_db.goalMilestones).join([
      innerJoin(_db.goals, _db.goals.id.equalsExp(_db.goalMilestones.goalId)),
    ])
      ..where(
        _db.goalMilestones.isDone.equals(true) &
            _db.goalMilestones.doneAt.isBiggerOrEqualValue(startMs) &
            _db.goalMilestones.doneAt.isSmallerThanValue(endMs) &
            _db.goals.deletedAt.isNull(),
      )
      ..orderBy([OrderingTerm.asc(_db.goalMilestones.doneAt)]);
    final milestoneRows = await milestoneQuery.get();

    final achievementRows = await (_db.select(_db.achievements)
          ..where(
            (a) =>
                a.deletedAt.isNull() &
                a.achievedOn.isBetweenValues(startIso, endIso),
          )
          ..orderBy([(a) => OrderingTerm.asc(a.achievedOn)]))
        .get();

    final entries = await (_db.select(_db.journalEntries)
          ..where(
            (e) =>
                e.mode.equals(_structuredMode) &
                e.deletedAt.isNull() &
                e.entryDate.isBetweenValues(startIso, endIso),
          )
          ..orderBy([(e) => OrderingTerm.asc(e.entryDate)]))
        .get();
    final proud = <String>[];
    final improve = <String>[];
    if (entries.isNotEmpty) {
      final order = {for (final (i, e) in entries.indexed) e.id: i};
      final answers = await (_db.select(_db.journalAnswers)
            ..where(
              (a) =>
                  a.entryId.isIn(order.keys) &
                  a.questionKey.isIn(const [_proudKey, _improveKey]),
            ))
          .get();
      answers.sort((a, b) => order[a.entryId]!.compareTo(order[b.entryId]!));
      for (final answer in answers) {
        final text = answer.answerText?.trim() ?? '';
        if (text.isEmpty) continue;
        (answer.questionKey == _proudKey ? proud : improve).add(text);
      }
    }

    return WeeklyReview(
      range: range,
      summaries: summaries,
      completedTasks: [for (final t in taskRows) t.title],
      milestones: [
        for (final r in milestoneRows)
          ReviewMilestone(
            goalTitle: r.readTable(_db.goals).title,
            title: r.readTable(_db.goalMilestones).title,
          ),
      ],
      achievements: [for (final a in achievementRows) a.title],
      proudOf: proud,
      improve: improve,
    );
  }
}
