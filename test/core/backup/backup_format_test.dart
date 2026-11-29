import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/backup/backup_format.dart';

BackupProblem? problemOf(String source, {int version = 3}) {
  try {
    parseBackup(source, currentSchemaVersion: version);
    return null;
  } on BackupException catch (e) {
    return e.problem;
  }
}

String valid({Object? format = 1, Object? version = 3, Object? tables}) {
  final t = tables ?? '{"notes":[{"id":"a","title":null,"n":1,"x":1.5,"ok":true}]}';
  return '{"app":"studytrack","format":$format,"schemaVersion":$version,'
      '"exportedAt":"2026-11-20T12:00:00.000Z","tables":$t}';
}

void main() {
  test('круг: encode -> parse возвращает те же данные', () {
    final text = encodeBackup(
      schemaVersion: 3,
      exportedAt: DateTime.utc(2026, 11, 20, 12),
      tables: {
        'notes': [
          {'id': 'a', 'title': null, 'n': 1, 'x': 1.5, 'body': 'Привет\n"мир"'},
        ],
      },
    );
    final file = parseBackup(text, currentSchemaVersion: 3);
    expect(file.schemaVersion, 3);
    expect(file.exportedAt, DateTime.utc(2026, 11, 20, 12));
    expect(file.tables['notes']!.single, {
      'id': 'a',
      'title': null,
      'n': 1,
      'x': 1.5,
      'body': 'Привет\n"мир"',
    });
  });

  test('bool превращается в 0/1', () {
    final file = parseBackup(valid(), currentSchemaVersion: 3);
    expect(file.tables['notes']!.single['ok'], 1);
  });

  test('не JSON', () => expect(problemOf('привет'), BackupProblem.notJson));
  test('JSON, но не объект', () => expect(problemOf('[1]'), BackupProblem.notBackup));
  test('чужое приложение', () => expect(problemOf('{"app":"other"}'), BackupProblem.notBackup));
  test('неизвестный формат', () => expect(problemOf(valid(format: 2)), BackupProblem.unsupportedFormat));
  test('новее приложения', () => expect(problemOf(valid(version: 4)), BackupProblem.newerVersion));
  test('старее — можно', () => expect(problemOf(valid(version: 2)), isNull));
  test('плохая версия', () => expect(problemOf(valid(version: '"x"')), BackupProblem.invalidData));
  test('tables не объект', () => expect(problemOf(valid(tables: '[]')), BackupProblem.invalidData));
  test('таблица не список', () => expect(problemOf(valid(tables: '{"notes":1}')), BackupProblem.invalidData));
  test('строка не объект', () => expect(problemOf(valid(tables: '{"notes":[1]}')), BackupProblem.invalidData));
  test('вложенное значение в ячейке', () => expect(problemOf(valid(tables: '{"notes":[{"a":[1]}]}')), BackupProblem.invalidData));
  test('нет exportedAt', () {
    expect(
      problemOf('{"app":"studytrack","format":1,"schemaVersion":3,"tables":{}}'),
      BackupProblem.invalidData,
    );
  });
}
