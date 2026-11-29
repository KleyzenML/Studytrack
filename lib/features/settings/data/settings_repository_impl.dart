import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/clock.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/domain/settings_repository.dart';

/// Хранит настройки в таблице app_settings (пары «ключ — значение»).
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';
  static const _nameKey = 'user_name';

  @override
  Future<AppPreferences> load() async {
    final rows = await _db.select(_db.appSettings).get();
    final values = {for (final row in rows) row.key: row.value};

    return AppPreferences(
      themeMode: AppThemeMode.values.asNameMap()[values[_themeKey]] ??
          AppThemeMode.system,
      language: AppLanguage.values.asNameMap()[values[_languageKey]] ??
          AppLanguage.system,
      userName: (values[_nameKey] ?? '').trim(),
    );
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    final now = nowUtcMs();
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.appSettings, [
        AppSettingsCompanion.insert(
          key: _themeKey,
          value: preferences.themeMode.name,
          updatedAt: now,
        ),
        AppSettingsCompanion.insert(
          key: _languageKey,
          value: preferences.language.name,
          updatedAt: now,
        ),
      ]);
      // Пустое имя не храним: строка просто удаляется.
      final name = preferences.userName.trim();
      if (name.isEmpty) {
        batch.deleteWhere(_db.appSettings, (row) => row.key.equals(_nameKey));
      } else {
        batch.insertAllOnConflictUpdate(_db.appSettings, [
          AppSettingsCompanion.insert(
            key: _nameKey,
            value: name,
            updatedAt: now,
          ),
        ]);
      }
    });
  }
}
