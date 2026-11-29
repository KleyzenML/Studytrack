import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:studytrack/core/backup/backup_files.dart';

/// Файл копии нельзя читать целиком, если он безумно большой: настоящая
/// копия — это текст на сотни килобайт.
const int _maxBackupBytes = 100 * 1024 * 1024;

class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  static const String _prefix = 'studytrack-backup-';

  @override
  Future<void> shareBackup({
    required String json,
    required String fileName,
  }) async {
    final dir = await getTemporaryDirectory();
    await _deleteOldCopies(dir);
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(json, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: fileName,
      ),
    );
    // Файл остаётся во временной папке приложения до следующей копии:
    // получатель мог ещё не успеть его забрать.
  }

  /// Старые копии во временной папке не копим.
  Future<void> _deleteOldCopies(Directory dir) async {
    try {
      await for (final entity in dir.list()) {
        if (entity is File && entity.uri.pathSegments.last.startsWith(_prefix)) {
          await entity.delete();
        }
      }
    } on FileSystemException {
      // Не вышло почистить — не повод ломать экспорт.
    }
  }

  @override
  Future<String?> pickBackup() async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    final length = await picked.length();
    if (length != null && length > _maxBackupBytes) {
      throw const FileSystemException('Файл слишком большой');
    }
    final bytes = await picked.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}
