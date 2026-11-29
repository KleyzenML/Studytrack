import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/data/analytics_repository_impl.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';
import 'package:studytrack/features/analytics/domain/analytics_repository.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/domain/weekly_review.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepositoryImpl(ref.watch(databaseProvider));
});

final trackersProvider = StreamProvider<List<Tracker>>((ref) {
  return ref.watch(analyticsRepositoryProvider).watchTrackers();
});

/// Все значения одного показателя.
final trackerEntriesProvider =
    StreamProvider.family<List<TrackerEntry>, String>((ref, trackerId) {
  return ref.watch(analyticsRepositoryProvider).watchEntries(trackerId);
});

/// Значения всех показателей за период.
final entriesInProvider =
    StreamProvider.family<List<TrackerEntry>, DateRange>((ref, range) {
  return ref.watch(analyticsRepositoryProvider).watchEntriesIn(range);
});

final journalSuggestionsProvider =
    StreamProvider.family<Map<String, double>, LocalDate>((ref, date) {
  return ref.watch(analyticsRepositoryProvider).watchJournalSuggestions(date);
});

final weeklyReviewProvider =
    StreamProvider.family<WeeklyReview, DateRange>((ref, range) {
  return ref.watch(analyticsRepositoryProvider).watchWeeklyReview(range);
});
