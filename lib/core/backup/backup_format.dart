import 'dart:convert';
import 'dart:typed_data';

/// Формат файла резервной копии:
/// `{ "app": "studytrack", "format": 1, "schemaVersion": N, "exportedAt": ...,
///    "tables": { "имя_таблицы": [ { колонка: значение, ... }, ... ] } }`.
/// Чистый Dart: без базы и без Flutter.
const String kBackupApp = 'studytrack';
const int kBackupFormat = 1;

/// Таблицы вне копии: настройки самого устройства (язык, тема, имя).
const Set<String> kBackupExcludedTables = {'app_settings'};

/// Что не так с файлом копии.
enum BackupProblem {
  /// Не JSON вообще.
  notJson,

  /// JSON, но не копия StudyTrack.
  notBackup,

  /// Копия неизвестного формата.
  unsupportedFormat,

  /// Копия сделана более новой версией приложения.
  newerVersion,

  /// Структура повреждена или не подходит к базе.
  invalidData,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail]);

  final BackupProblem problem;

  /// Подробность для отладки; пользователю не показывается и не содержит
  /// записей пользователя.
  final String? detail;

  @override
  String toString() => 'BackupException($problem${detail == null ? '' : ': $detail'})';
}

typedef BackupRow = Map<String, Object?>;

class BackupFile {
  const BackupFile({
    required this.schemaVersion,
    required this.exportedAt,
    required this.tables,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final Map<String, List<BackupRow>> tables;
}

String encodeBackup({
  required int schemaVersion,
  required DateTime exportedAt,
  required Map<String, List<BackupRow>> tables,
}) {
  for (final rows in tables.values) {
    for (final row in rows) {
      for (final value in row.values) {
        if (value is Uint8List) {
          // В схеме нет двоичных колонок; если появятся — формат нужно
          // расширить, а не молча потерять данные.
          throw StateError('Двоичные значения в копии не поддерживаются');
        }
      }
    }
  }
  return jsonEncode({
    'app': kBackupApp,
    'format': kBackupFormat,
    'schemaVersion': schemaVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'tables': tables,
  });
}

/// Разбирает и проверяет файл. Ничего не знает о базе: соответствие таблиц и
/// колонок схеме проверяет сервис.
BackupFile parseBackup(String source, {required int currentSchemaVersion}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    throw const BackupException(BackupProblem.notJson);
  }
  if (decoded is! Map<String, dynamic>) {
    throw const BackupException(BackupProblem.notBackup);
  }
  if (decoded['app'] != kBackupApp) {
    throw const BackupException(BackupProblem.notBackup);
  }
  final format = decoded['format'];
  if (format is! int || format != kBackupFormat) {
    throw BackupException(BackupProblem.unsupportedFormat, '$format');
  }
  final version = decoded['schemaVersion'];
  if (version is! int || version < 1) {
    throw const BackupException(BackupProblem.invalidData, 'schemaVersion');
  }
  if (version > currentSchemaVersion) {
    throw BackupException(BackupProblem.newerVersion, '$version');
  }
  final exportedRaw = decoded['exportedAt'];
  final exportedAt = exportedRaw is String ? DateTime.tryParse(exportedRaw) : null;
  if (exportedAt == null) {
    throw const BackupException(BackupProblem.invalidData, 'exportedAt');
  }
  final rawTables = decoded['tables'];
  if (rawTables is! Map<String, dynamic>) {
    throw const BackupException(BackupProblem.invalidData, 'tables');
  }

  final tables = <String, List<BackupRow>>{};
  for (final entry in rawTables.entries) {
    final rawRows = entry.value;
    if (rawRows is! List<dynamic>) {
      throw BackupException(BackupProblem.invalidData, 'table ${entry.key}');
    }
    final rows = <BackupRow>[];
    for (final rawRow in rawRows) {
      if (rawRow is! Map<String, dynamic>) {
        throw BackupException(BackupProblem.invalidData, 'row in ${entry.key}');
      }
      final row = <String, Object?>{};
      for (final cell in rawRow.entries) {
        final value = cell.value;
        if (value == null || value is int || value is double || value is String) {
          row[cell.key] = value;
        } else if (value is bool) {
          row[cell.key] = value ? 1 : 0;
        } else {
          throw BackupException(
            BackupProblem.invalidData,
            'value in ${entry.key}.${cell.key}',
          );
        }
      }
      rows.add(row);
    }
    tables[entry.key] = rows;
  }

  return BackupFile(
    schemaVersion: version,
    exportedAt: exportedAt,
    tables: tables,
  );
}
