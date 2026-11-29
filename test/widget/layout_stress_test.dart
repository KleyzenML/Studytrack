import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/router/app_router.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';

// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

/// Проверка «тесного» случая: узкий телефон (320 dp), русский язык и самый
/// крупный системный шрифт. Любое переполнение (жёлто-чёрная полоса в
/// приложении) в тесте становится ошибкой, а имя экрана указано в названии.
void main() {
  const routes = <String, String>{
    'Главная': AppRoutes.home,
    'Дневник': AppRoutes.journal,
    'Календарь дневника': AppRoutes.journalCalendar,
    'Заметки': AppRoutes.notes,
    'Задачи': AppRoutes.tasks,
    'Цели': AppRoutes.goals,
    'Самоанализ': AppRoutes.analytics,
    'Показатели': AppRoutes.trackers,
    'Недельный обзор': AppRoutes.weeklyReview,
    'Письма себе': AppRoutes.letters,
    'Настройки': AppRoutes.settings,
    'Корзина': AppRoutes.trash,
  };

  for (final scale in [1.0, 2.0]) {
    for (final entry in routes.entries) {
      testWidgets('без переполнения: ${entry.key}, шрифт x$scale', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpApp(
          tester,
          initial: const AppPreferences(
            themeMode: AppThemeMode.light,
            language: AppLanguage.ru,
          ),
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        );
        container.read(routerProvider).go(entry.value);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
