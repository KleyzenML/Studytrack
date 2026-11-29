import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/features/settings/data/settings_repository_impl.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SettingsRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  const base = AppPreferences(
    themeMode: AppThemeMode.light,
    language: AppLanguage.ru,
  );

  test('по умолчанию имени нет', () async {
    expect((await repository.load()).userName, '');
  });

  test('имя сохраняется и читается обратно', () async {
    await repository.save(base.copyWith(userName: 'Аня'));
    final loaded = await repository.load();
    expect(loaded.userName, 'Аня');
    expect(loaded.themeMode, AppThemeMode.light);
  });

  test('пустое имя не хранится: строка удаляется', () async {
    await repository.save(base.copyWith(userName: 'Аня'));
    expect(await db.select(db.appSettings).get(), hasLength(3));

    await repository.save(base.copyWith(userName: '  '));

    expect((await repository.load()).userName, '');
    expect(await db.select(db.appSettings).get(), hasLength(2));
  });

  test('имя участвует в сравнении настроек', () {
    expect(base == base.copyWith(userName: 'Аня'), isFalse);
    expect(base.copyWith(userName: 'Аня') == base.copyWith(userName: 'Аня'), isTrue);
  });
}
