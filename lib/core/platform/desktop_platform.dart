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

/// Там, где приложение не умеет показывать уведомления в закрытом виде.
bool get hasNoScheduledNotifications => kIsWeb || isDesktopPlatform;
