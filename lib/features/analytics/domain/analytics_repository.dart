import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/domain/weekly_review.dart';

abstract interface class AnalyticsRepository {
  /// Все показатели: встроенные, затем свои.
  Stream<List<Tracker>> watchTrackers();

  Future<void> setActive(String id, {required bool active});

  /// Создаёт свой показатель. Неверные данные — ArgumentError.
  Future<String> createTracker(TrackerDraft draft);

  /// Меняет название, единицу и границы своего показателя. Тип не меняется.
  Future<void> updateTracker(String id, TrackerDraft draft);

  /// Удаляет свой показатель вместе с историей. Встроенные не удаляются
  /// (их можно только выключить).
  Future<void> deleteTracker(String id);

  /// Все значения одного показателя, сначала свежие.
  Stream<List<TrackerEntry>> watchEntries(String trackerId);

  /// Значения всех показателей за период.
  Stream<List<TrackerEntry>> watchEntriesIn(DateRange range);

  /// Записывает значение за день (одно на показатель в день: повтор
  /// заменяет прежнее). Неверное значение — ArgumentError.
  Future<void> setEntry(
    String trackerId,
    LocalDate date,
    double value, {
    String? note,
  });

  Future<void> deleteEntry(String trackerId, LocalDate date);

  /// Подсказки из структурированной записи дневника за [date]:
  /// ключ встроенного показателя (mood, energy) → значение.
  Stream<Map<String, double>> watchJournalSuggestions(LocalDate date);

  Stream<WeeklyReview> watchWeeklyReview(DateRange range);

  /// Создаёт недостающие встроенные показатели (безопасно вызывать часто).
  Future<void> ensureBuiltinTrackers();
}
