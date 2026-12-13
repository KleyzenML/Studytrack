import 'package:flutter/foundation.dart';

/// Компьютерная версия (Windows, macOS, Linux).
bool get isDesktopPlatform {
  if (kIsWeb) return false;
  switch (defaultTargetPlatform) {
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return true;
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.fuchsia:
      return false;
  }
}

bool get isWindowsPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

/// Совсем без уведомлений: браузер, macOS, Linux.
bool get hasNoNotifications =>
    kIsWeb || (isDesktopPlatform && !isWindowsPlatform);

/// Уведомления есть, но только пока приложение запущено (Windows).
bool get notificationsOnlyWhileOpen => isWindowsPlatform;
