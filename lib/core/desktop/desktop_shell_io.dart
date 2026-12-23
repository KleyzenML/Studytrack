import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/core/desktop/windows_autostart.dart';
import 'package:studytrack/core/platform/desktop_platform.dart';

const String _keyOpen = 'open';
const String _keyAutostart = 'autostart';
const String _keyQuit = 'quit';

DesktopShell? _shell;

/// Настраивает окно и значок в трее (только Windows). Закрытие окна
/// прячет программу в трей, чтобы напоминания приходили весь день.
Future<void> setupDesktopShell({required bool startMinimized}) async {
  if (!isWindowsPlatform) return;
  final shell = DesktopShell();
  _shell = shell;
  await shell.init(startMinimized: startMinimized);
}

/// Показывает главное окно (например, после нажатия на уведомление).
Future<void> showMainWindow() async {
  final shell = _shell;
  if (shell == null) return;
  await shell.showWindow();
}

class DesktopShell with TrayListener, WindowListener {
  final WindowsAutostart _autostart = WindowsAutostart();
  late AppLocalizations _l10n;
  bool _autostartOn = false;

  /// Подписи берём из файлов перевода по языку Windows: до первого кадра
  /// у приложения ещё нет контекста с настройками языка.
  AppLocalizations _lookupL10n() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return lookupAppLocalizations(Locale(code == 'ru' ? 'ru' : 'en'));
  }

  Future<void> init({required bool startMinimized}) async {
    _l10n = _lookupL10n();

    await windowManager.ensureInitialized();
    await windowManager.setPreventClose(true);
    windowManager.addListener(this);

    await windowManager.waitUntilReadyToShow(const WindowOptions(), () async {
      if (startMinimized) {
        await windowManager.hide();
      } else {
        await windowManager.show();
        await windowManager.focus();
      }
    });

    try {
      await trayManager.setIcon('assets/tray/tray.ico');
      await trayManager.setToolTip(_l10n.trayTooltip);
      trayManager.addListener(this);
      await _rebuildMenu();
    } catch (error) {
      // Нет трея: тогда закрытие окна должно закрывать программу.
      debugPrint('Значок в трее не создан: ${error.runtimeType}');
      await windowManager.setPreventClose(false);
    }
  }

  Future<void> _rebuildMenu() async {
    _autostartOn = await _autostart.isEnabled();
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: _keyOpen, label: _l10n.trayOpen),
          MenuItem.checkbox(
            key: _keyAutostart,
            label: _l10n.trayAutostart,
            checked: _autostartOn,
          ),
          MenuItem.separator(),
          MenuItem(key: _keyQuit, label: _l10n.trayQuit),
        ],
      ),
    );
  }

  Future<void> showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _quit() async {
    await trayManager.destroy();
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
  }

  // Закрытие окна крестиком: прячем в трей вместо выхода.
  @override
  void onWindowClose() async {
    final prevent = await windowManager.isPreventClose();
    if (prevent) {
      await windowManager.hide();
    }
  }

  @override
  void onTrayIconMouseDown() {
    unawaited(showWindow());
  }

  @override
  void onTrayIconRightMouseDown() {
    unawaited(trayManager.popUpContextMenu());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case _keyOpen:
        unawaited(showWindow());
      case _keyAutostart:
        unawaited(_toggleAutostart());
      case _keyQuit:
        unawaited(_quit());
    }
  }

  Future<void> _toggleAutostart() async {
    if (_autostartOn) {
      await _autostart.disable();
    } else {
      await _autostart.enable();
    }
    await _rebuildMenu();
  }
}
