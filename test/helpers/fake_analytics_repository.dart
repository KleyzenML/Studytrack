import 'dart:async';

import 'package:studytrack/core/database/seeds/builtin_trackers.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/analytics_repository.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/domain/weekly_review.dart';

/// Аналитика в памяти для виджет-тестов. Встроенные показатели выключены.
class FakeAnalyticsRepository implements AnalyticsRepository {
  FakeAnalyticsRepository() {
    for (final (index, def) in builtinTrackerDefs.indexed) {
      _trackers.add(
        Tracker(
          id: 'builtin_${def.key}',
          key: def.key,
          name: def.name,
          type: TrackerType.fromCode(def.valueType),
          unit: def.unit,
          minValue: def.minValue,
          maxValue: def.maxValue,
          isBuiltin: true,
          isActive: false,
          sortOrder: index,
        ),
      );
    }
  }

  final _trackers = <Tracker>[];
  final _entries = <String, TrackerEntry>{};
  final _changes = StreamController<void>.broadcast();
  int _next = 0;

  /// Подсказки из дневника (ключ mood / energy → значение).
  Map<String, double> suggestions = {};

  /// Готовые недельные обзоры по неделям; для остальных — пустой.
  final reviews = <DateRange, WeeklyReview>{};

  List<Tracker> get trackers => List.unmodifiable(_trackers);
  List<TrackerEntry> get entries => _entries.values.toList();

  Tracker byKey(String key) => _trackers.firstWhere((t) => t.key == key);

  /// Для начальных данных в тестах.
  void addEntry(String trackerId, LocalDate date, double value) {
    _entries['$trackerId|${date.toIso()}'] = TrackerEntry(
      id: 'e${_next++}',
      trackerId: trackerId,
      date: date,
      value: value,
    );
    _changes.add(null);
  }

  void activate(String key) {
    final i = _trackers.indexWhere((t) => t.key == key);
    _trackers[i] = _copy(_trackers[i], isActive: true);
    _changes.add(null);
  }

  Tracker _copy(Tracker t, {bool? isActive}) => Tracker(
        id: t.id,
        key: t.key,
        name: t.name,
        type: t.type,
        unit: t.unit,
        minValue: t.minValue,
        maxValue: t.maxValue,
        isBuiltin: t.isBuiltin,
        isActive: isActive ?? t.isActive,
        sortOrder: t.sortOrder,
      );

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<List<Tracker>> watchTrackers() => _watch(() => List.of(_trackers));

  @override
  Future<void> setActive(String id, {required bool active}) async {
    final i = _trackers.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _trackers[i] = _copy(_trackers[i], isActive: active);
    _changes.add(null);
  }

  @override
  Future<String> createTracker(TrackerDraft draft) async {
    final error = draft.validate();
    if (error != null) throw ArgumentError('$error');
    final id = 'custom_${_next++}';
    _trackers.add(
      Tracker(
        id: id,
        key: null,
        name: TrackerDraft.cleanName(draft.name),
        type: draft.type,
        unit: draft.cleanUnit(),
        minValue: draft.minValue,
        maxValue: draft.maxValue,
        isBuiltin: false,
        isActive: true,
        sortOrder: _trackers.length,
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> updateTracker(String id, TrackerDraft draft) async {
    final i = _trackers.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final old = _trackers[i];
    _trackers[i] = Tracker(
      id: old.id,
      key: old.key,
      name: TrackerDraft.cleanName(draft.name),
      type: old.type,
      unit: draft.cleanUnit(),
      minValue: draft.minValue,
      maxValue: draft.maxValue,
      isBuiltin: old.isBuiltin,
      isActive: old.isActive,
      sortOrder: old.sortOrder,
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteTracker(String id) async {
    _trackers.removeWhere((t) => t.id == id);
    _entries.removeWhere((_, e) => e.trackerId == id);
    _changes.add(null);
  }

  @override
  Stream<List<TrackerEntry>> watchEntries(String trackerId) => _watch(() {
        final list = [
          for (final e in _entries.values)
            if (e.trackerId == trackerId) e,
        ]..sort((a, b) => b.date.compareTo(a.date));
        return list;
      });

  @override
  Stream<List<TrackerEntry>> watchEntriesIn(DateRange range) => _watch(() {
        final list = [
          for (final e in _entries.values)
            if (range.contains(e.date)) e,
        ]..sort((a, b) => a.date.compareTo(b.date));
        return list;
      });

  @override
  Future<void> setEntry(
    String trackerId,
    LocalDate date,
    double value, {
    String? note,
  }) async {
    final tracker = _trackers.firstWhere((t) => t.id == trackerId);
    if (!isValidEntryValue(tracker, value)) {
      throw ArgumentError('Значение вне границ: $value');
    }
    addEntry(trackerId, date, value);
  }

  @override
  Future<void> deleteEntry(String trackerId, LocalDate date) async {
    _entries.remove('$trackerId|${date.toIso()}');
    _changes.add(null);
  }

  @override
  Stream<Map<String, double>> watchJournalSuggestions(LocalDate date) =>
      _watch(() => Map.of(suggestions));

  @override
  Stream<WeeklyReview> watchWeeklyReview(DateRange range) =>
      _watch(() => reviews[range] ?? WeeklyReview(range: range));

  @override
  Future<void> ensureBuiltinTrackers() async {}
}
