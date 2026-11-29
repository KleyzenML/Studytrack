import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/features/settings/domain/app_preferences.dart';

// Из папки test/ вспомогательный файл можно подключить только относительным путём.
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

void main() {
  testWidgets('при запуске открыта вкладка «Главная»', (tester) async {
    await pumpApp(tester);

    // Новому пользователю вместо пустой панели предлагаем с чего начать.
    expect(find.text('Where shall we start?'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('в нижней панели пять вкладок', (tester) async {
    await pumpApp(tester);

    expect(find.byType(NavigationDestination), findsNWidgets(5));
  });

  testWidgets('переход по вкладкам меняет экран и заголовок', (tester) async {
    await pumpApp(tester);

    final tabs = {
      'Journal': 'No entries yet',
      'Notes': 'No notes yet',
      'Tasks': 'No tasks yet',
      'Goals': 'No goals yet',
    };

    for (final entry in tabs.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(entry.key),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
    }
  });

  testWidgets('боковое меню открывает Аналитику и возвращает назад',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();

    expect(find.text('Choose what you want to track'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('настройки: тема сохраняется и применяется', (tester) async {
    final repository = await pumpApp(tester);

    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
    expect(repository.saved.themeMode, AppThemeMode.dark);
  });

  testWidgets('настройки: язык переключается без перезапуска',
      (tester) async {
    final repository = await pumpApp(tester);

    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Язык'), findsOneWidget);
    expect(repository.saved.language, AppLanguage.ru);
  });

  testWidgets('русский интерфейс помещается на узком экране с шрифтом ×1.3',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(
      tester,
      initial: const AppPreferences(
        themeMode: AppThemeMode.dark,
        language: AppLanguage.ru,
      ),
    );

    for (final label in ['Главная', 'Дневник', 'Заметки', 'Задачи', 'Цели']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    // Любое переполнение вёрстки в тестах превращается в исключение.
    expect(tester.takeException(), isNull);
  });
}
