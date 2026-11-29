import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/journal/data/journal_repository_impl.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_query.dart';
import 'package:studytrack/features/journal/domain/journal_repository.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepositoryImpl(ref.watch(databaseProvider));
});

/// Все не удалённые записи. Обновляется сам.
final allJournalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  return ref.watch(journalRepositoryProvider).watchEntries();
});

final journalQueryProvider = NotifierProvider<JournalQueryController, String>(
  JournalQueryController.new,
);

class JournalQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

/// Записи после поиска, новые сверху.
final visibleJournalProvider = Provider<AsyncValue<List<JournalEntry>>>((ref) {
  final query = ref.watch(journalQueryProvider);
  return ref.watch(allJournalEntriesProvider).whenData(
        (entries) => searchJournal(entries, query),
      );
});

/// Записи по дням — для календаря.
final journalByDayProvider = Provider<Map<LocalDate, List<JournalEntry>>>((ref) {
  final entries =
      ref.watch(allJournalEntriesProvider).value ?? const <JournalEntry>[];
  return entriesByDay(entries);
});
