import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/reminder_host.dart';
import 'package:studytrack/app/router/app_router.dart';
import 'package:studytrack/app/theme/app_theme.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';

/// Корневой виджет: подключает темы, язык и навигацию.
class StudyTrackApp extends ConsumerWidget {
  const StudyTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(settingsControllerProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
      builder: (context, child) =>
          ReminderHost(child: child ?? const SizedBox.shrink()),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // null — следовать языку телефона.
      locale: switch (preferences.language) {
        AppLanguage.system => null,
        AppLanguage.ru => const Locale('ru'),
        AppLanguage.en => const Locale('en'),
      },
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (preferences.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
    );
  }
}
