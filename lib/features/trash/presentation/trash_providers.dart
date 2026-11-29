import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/trash/data/trash_repository_impl.dart';
import 'package:studytrack/features/trash/domain/trash_item.dart';
import 'package:studytrack/features/trash/domain/trash_repository.dart';

final trashRepositoryProvider = Provider<TrashRepository>((ref) {
  return TrashRepositoryImpl(ref.watch(databaseProvider));
});

final trashItemsProvider = StreamProvider<List<TrashItem>>((ref) {
  return ref.watch(trashRepositoryProvider).watchItems();
});

/// Часы экрана корзины («осталось дней»). В тестах подменяются.
final trashClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});
