import 'package:studytrack/core/backup/backup_files.dart';
import 'package:studytrack/core/backup/backup_format.dart';
import 'package:studytrack/core/backup/backup_service.dart';

/// Служба копий в памяти для виджет-тестов: запоминает вызовы.
class FakeBackupService implements BackupService {
  FakeBackupService({this.previewProblem, this.restoreFails = false});

  final BackupProblem? previewProblem;
  final bool restoreFails;

  int exportCalls = 0;
  final List<String> restored = [];
  int deleteAllCalls = 0;

  @override
  Future<String> exportJson() async {
    exportCalls++;
    return '{"fake":true}';
  }

  @override
  BackupPreview preview(String json) {
    final problem = previewProblem;
    if (problem != null) throw BackupException(problem);
    return BackupPreview(
      exportedAt: DateTime.utc(2026, 11, 20, 12),
      schemaVersion: 3,
      counts: const {'notes': 4, 'tasks': 2, 'journal_entries': 1, 'sealed_letters': 3, 'goals': 5},
    );
  }

  @override
  Future<void> restore(String json) async {
    if (restoreFails) throw StateError('сбой');
    restored.add(json);
  }

  @override
  Future<void> deleteAll() async {
    deleteAllCalls++;
  }
}

class FakeBackupFiles implements BackupFiles {
  FakeBackupFiles({this.picked});

  /// Что «выберет» пользователь; null — откажется.
  String? picked;

  final List<String> sharedNames = [];
  final List<String> sharedJson = [];

  @override
  Future<void> shareBackup({required String json, required String fileName}) async {
    sharedJson.add(json);
    sharedNames.add(fileName);
  }

  @override
  Future<String?> pickBackup() async => picked;
}
