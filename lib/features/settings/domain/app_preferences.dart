/// Выбор темы. system — следовать настройке телефона.
enum AppThemeMode { system, light, dark }

/// Выбор языка интерфейса. system — следовать настройке телефона.
enum AppLanguage { system, ru, en }

/// Пользовательские настройки внешнего вида.
class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.language,
    this.userName = '',
  });

  static const AppPreferences defaults = AppPreferences(
    themeMode: AppThemeMode.system,
    language: AppLanguage.system,
  );

  final AppThemeMode themeMode;
  final AppLanguage language;

  /// Имя для приветствия на главном экране. Пусто — не задано.
  final String userName;

  AppPreferences copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    String? userName,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      userName: userName ?? this.userName,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.userName == userName;

  @override
  int get hashCode => Object.hash(themeMode, language, userName);
}
