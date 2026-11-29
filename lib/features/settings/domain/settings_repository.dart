import 'package:studytrack/features/settings/domain/app_preferences.dart';

/// Доступ к сохранённым настройкам. Экраны работают только с этим
/// интерфейсом и ничего не знают о базе данных.
abstract class SettingsRepository {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences preferences);
}
