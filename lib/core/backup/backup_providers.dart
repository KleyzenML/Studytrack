import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/backup/backup_files.dart';
import 'package:studytrack/core/backup/backup_service.dart';
import 'package:studytrack/core/backup/backup_service_impl.dart';
import 'package:studytrack/core/database/database_provider.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupServiceImpl(ref.watch(databaseProvider));
});

/// Файловые операции подключает main.dart (реальные) или тест (поддельные):
/// плагинам нужна платформа, а юнит-тестам — нет.
final backupFilesProvider = Provider<BackupFiles>((ref) {
  throw UnimplementedError('backupFilesProvider не подключён');
});
