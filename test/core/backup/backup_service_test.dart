import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/backup/backup_format.dart';
import 'package:studytrack/core/backup/backup_service_impl.dart';
import 'package:studytrack/core/database/app_database.dart';

void main() {
  late AppDatabase db;
  late BackupServiceImpl service;
  final fixed = DateTime.utc(2026, 11, 20, 12);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    service = BackupServiceImpl(db, clock: () => fixed);
    await _seed(db);
  });

  tearDown(() async {
    await db.close();
  });

  /// Все таблицы копии, строки отсортированы: сравнение не зависит от порядка.
  Future<Map<String, List<String>>> snapshot() async {
    final data = (jsonDecode(await service.exportJson()) as Map)['tables'] as Map;
    return {
      for (final e in data.entries)
        e.key as String: [for (final r in e.value as List) jsonEncode(r)]..sort(),
    };
  }

  test('в копию не попадают настройки устройства', () async {
    await db.customStatement(
      "INSERT INTO app_settings (key, value, updated_at) VALUES ('user_name', 'Аня', 1)",
    );
    final tables = (jsonDecode(await service.exportJson()) as Map)['tables'] as Map;
    expect(tables.containsKey('app_settings'), isFalse);
    expect(tables['notes'], hasLength(2));
  });

  test('круг: экспорт -> стирание -> импорт возвращает всё как было', () async {
    final before = await snapshot();
    final json = await service.exportJson();

    await service.deleteAll();
    expect((await snapshot())['notes'], isEmpty);

    await service.restore(json);
    expect(await snapshot(), before);
  });

  test('импорт заменяет текущие данные, а не дополняет', () async {
    final json = await service.exportJson();
    await db.customStatement(
      "INSERT INTO notes (id, title, content, is_pinned, created_at, updated_at) "
      "VALUES ('extra', 'Лишняя', '', 0, 1, 1)",
    );
    await service.restore(json);
    final ids = (await db.select(db.notes).get()).map((n) => n.id).toSet();
    expect(ids, {'n1', 'n2'});
  });

  test('запечатанное письмо переживает копию вместе с временем открытия', () async {
    final json = await service.exportJson();
    await service.deleteAll();
    await service.restore(json);
    final letter = await db.select(db.sealedLetters).getSingle();
    expect(letter.body, 'Привет из прошлого');
    expect(letter.openLocal, '2030-01-01T09:00');
    expect(letter.openedAt, isNull);
  });

  test('preview считает только живые записи и не трогает базу', () async {
    final preview = service.preview(await service.exportJson());
    expect(preview.exportedAt, fixed);
    expect(preview.notes, 1); // вторая заметка в корзине
    expect(preview.letters, 1);
    expect(preview.goals, 1);
    expect((await db.select(db.notes).get()), hasLength(2));
  });

  test('повреждённый файл не меняет базу', () async {
    final before = await snapshot();
    await expectLater(
      service.restore('не json'),
      throwsA(isA<BackupException>()),
    );
    expect(await snapshot(), before);
  });

  test('неизвестная колонка отклоняется до изменений', () async {
    final before = await snapshot();
    final map = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    ((map['tables'] as Map)['notes'] as List).first['no_such_column'] = 1;
    await expectLater(
      service.restore(jsonEncode(map)),
      throwsA(isA<BackupException>()),
    );
    expect(await snapshot(), before);
  });

  test('неизвестная таблица отклоняется', () async {
    final map = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    (map['tables'] as Map)['ghosts'] = [];
    await expectLater(
      service.restore(jsonEncode(map)),
      throwsA(isA<BackupException>()),
    );
  });

  test('нарушенная связь откатывает всё: прежние данные целы', () async {
    final before = await snapshot();
    final map = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    ((map['tables'] as Map)['goal_milestones'] as List).first['goal_id'] = 'нет-такой';
    await expectLater(
      service.restore(jsonEncode(map)),
      throwsA(
        isA<BackupException>().having((e) => e.problem, 'problem', BackupProblem.invalidData),
      ),
    );
    expect(await snapshot(), before);
  });

  test('копия более новой версии отклоняется', () async {
    final map = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    map['schemaVersion'] = db.schemaVersion + 1;
    await expectLater(
      service.restore(jsonEncode(map)),
      throwsA(
        isA<BackupException>().having((e) => e.problem, 'problem', BackupProblem.newerVersion),
      ),
    );
  });

  test('копия без встроенных показателей: они создаются заново', () async {
    final map = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    (map['tables'] as Map)['trackers'] = [];
    (map['tables'] as Map)['analytics_entries'] = [];
    await service.restore(jsonEncode(map));
    final trackers = await db.select(db.trackers).get();
    expect(trackers, hasLength(7));
    expect(trackers.every((t) => !t.isActive), isTrue);
  });

  test('deleteAll стирает всё, оставляя 7 выключенных встроенных показателей и настройки', () async {
    await db.customStatement(
      "INSERT INTO app_settings (key, value, updated_at) VALUES ('user_name', 'Аня', 1)",
    );
    await service.deleteAll();
    expect(await db.select(db.notes).get(), isEmpty);
    expect(await db.select(db.sealedLetters).get(), isEmpty);
    expect(await db.select(db.goals).get(), isEmpty);
    expect(await db.select(db.goalMilestones).get(), isEmpty);
    expect(await db.select(db.categories).get(), isEmpty);
    final trackers = await db.select(db.trackers).get();
    expect(trackers, hasLength(7));
    expect(trackers.every((t) => t.isBuiltin && !t.isActive), isTrue);
    expect(await db.select(db.appSettings).get(), hasLength(1));
  });

  test('после импорта экраны узнают об изменении (потоки обновляются)', () async {
    final json = await service.exportJson();
    await service.deleteAll();
    final stream = db.select(db.notes).watch();
    final seen = <int>[];
    final sub = stream.listen((rows) => seen.add(rows.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await service.restore(json);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(seen.first, 0);
    expect(seen.last, 2);
  });
}

Future<void> _seed(AppDatabase db) async {
  Future<void> run(String sql) => db.customStatement(sql);
  await run("INSERT INTO categories (id, kind, name, sort_order) VALUES ('c1', 'note', 'Учёба', 0)");
  await run("INSERT INTO notes (id, title, content, category_id, is_pinned, created_at, updated_at) "
      "VALUES ('n1', 'Конспект', 'Текст\nс переносом и \"кавычками\"', 'c1', 1, 10, 20)");
  await run("INSERT INTO notes (id, title, content, is_pinned, created_at, updated_at, deleted_at) "
      "VALUES ('n2', 'В корзине', '', 0, 10, 20, 30)");
  await run("INSERT INTO goals (id, title, description, horizon, status, created_at, updated_at) "
      "VALUES ('g1', 'Цель', '', 'short', 'active', 1, 1)");
  await run("INSERT INTO goal_milestones (id, goal_id, title, is_done, sort_order) "
      "VALUES ('m1', 'g1', 'Этап', 0, 0)");
  await run("INSERT INTO sealed_letters (id, title, body, open_local, notification_id, created_at, updated_at) "
      "VALUES ('l1', 'Себе', 'Привет из прошлого', '2030-01-01T09:00', 2000000001, 1, 1)");
}
