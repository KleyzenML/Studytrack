import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/app_database.dart';

/// Единственный экземпляр базы на всё приложение.
/// В тестах подменяется на базу в памяти.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});
