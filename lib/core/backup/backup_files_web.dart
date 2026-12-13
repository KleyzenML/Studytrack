import 'dart:convert';
import 'dart:js_interop';

import 'package:file_picker/file_picker.dart';
import 'package:web/web.dart' as web;

import 'package:studytrack/core/backup/backup_files.dart';

BackupFiles createPlatformBackupFiles() => const WebBackupFiles();

/// Копия в браузере: файл скачивается (на iPhone он попадает в приложение
/// «Файлы»), восстановление — выбор файла через системное окно.
class WebBackupFiles implements BackupFiles {
  const WebBackupFiles();

  static const int _maxBackupBytes = 100 * 1024 * 1024;

  @override
  Future<void> shareBackup({
    required String json,
    required String fileName,
  }) async {
    final bytes = utf8.encode(json);
    final blob = web.Blob(
      <JSAny>[bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }

  @override
  Future<String?> pickBackup() async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    final length = await picked.length();
    if (length != null && length > _maxBackupBytes) {
      throw StateError('Файл слишком большой');
    }
    final bytes = await picked.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}
