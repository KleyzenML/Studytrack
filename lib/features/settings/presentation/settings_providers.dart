import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/features/settings/data/settings_repository_impl.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(databaseProvider));
});

/// Настройки, загруженные при запуске приложения (до первого кадра, чтобы
/// не было мигания не той темой). Подставляются в main.dart.
final initialPreferencesProvider = Provider<AppPreferences>((ref) {
  return AppPreferences.defaults;
});

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppPreferences>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(initialPreferencesProvider);

  Future<void> setThemeMode(AppThemeMode mode) {
    return _update(state.copyWith(themeMode: mode));
  }

  Future<void> setLanguage(AppLanguage language) {
    return _update(state.copyWith(language: language));
  }

  Future<void> setUserName(String name) {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return _update(state.copyWith(userName: clean.length > 40 ? clean.substring(0, 40) : clean));
  }

  /// Сначала меняем экран (мгновенно), потом сохраняем. Если сохранить не
  /// удалось, возвращаем прежнее значение, чтобы экран не врал.
  Future<void> _update(AppPreferences next) async {
    final previous = state;
    state = next;
    try {
      await ref.read(settingsRepositoryProvider).save(next);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}
