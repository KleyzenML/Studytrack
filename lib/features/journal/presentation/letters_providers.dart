import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/journal/data/letters_repository_impl.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/domain/letters_repository.dart';

final lettersRepositoryProvider = Provider<LettersRepository>((ref) {
  return LettersRepositoryImpl(ref.watch(databaseProvider));
});

final allLettersProvider = StreamProvider<List<Letter>>((ref) {
  return ref.watch(lettersRepositoryProvider).watchLetters();
});

/// Часы экрана писем. В тестах подменяются.
final letterClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});
