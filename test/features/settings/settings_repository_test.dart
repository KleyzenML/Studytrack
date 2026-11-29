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

  test('в чистой базе возвращаются настройки по умолчанию', () async {
    expect(await repository.load(), AppPreferences.defaults);
  });

  test('сохранённые настройки читаются обратно', () async {
    const saved = AppPreferences(
      themeMode: AppThemeMode.dark,
      language: AppLanguage.ru,
    );

    await repository.save(saved);

    expect(await repository.load(), saved);
  });

  test('повторное сохранение заменяет значения, а не дублирует', () async {
    await repository.save(
      const AppPreferences(
        themeMode: AppThemeMode.dark,
        language: AppLanguage.ru,
      ),
    );
    await repository.save(
      const AppPreferences(
        themeMode: AppThemeMode.light,
        language: AppLanguage.en,
      ),
    );

    final loaded = await repository.load();
    expect(loaded.themeMode, AppThemeMode.light);
    expect(loaded.language, AppLanguage.en);
    expect(await db.select(db.appSettings).get(), hasLength(2));
  });

  test('неизвестное значение в базе даёт значение по умолчанию', () async {
    await db.into(db.appSettings).insert(
          AppSettingsCompanion.insert(
            key: 'theme_mode',
            value: 'neon',
            updatedAt: 1,
          ),
        );

    expect((await repository.load()).themeMode, AppThemeMode.system);
  });
}
