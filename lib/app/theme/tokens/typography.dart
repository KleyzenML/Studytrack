import 'package:material_ui/material_ui.dart';

/// Шрифты. Пока используется системный шрифт Android (он поддерживает
/// кириллицу). Когда добавим свои шрифты, достаточно прописать имена здесь.
abstract final class StFonts {
  static const String? body = null;
  static const String? display = null;
}

/// Шкала текста: Display 32/40, Headline 24/32, Title 18/26,
/// Body 16/24, Label 13/18, Caption 12/16 (размер/высота строки).
TextTheme buildStTextTheme(ColorScheme scheme) {
  TextStyle style(
    double size,
    double lineHeight,
    FontWeight weight, {
    String? family,
  }) {
    return TextStyle(
      fontFamily: family ?? StFonts.body,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: 0,
    );
  }

  return TextTheme(
    displaySmall: style(32, 40, FontWeight.w600, family: StFonts.display),
    headlineMedium: style(24, 32, FontWeight.w600, family: StFonts.display),
    titleLarge: style(18, 26, FontWeight.w600),
    titleMedium: style(16, 24, FontWeight.w600),
    bodyLarge: style(16, 24, FontWeight.w400),
    bodyMedium: style(14, 20, FontWeight.w400),
    bodySmall: style(12, 16, FontWeight.w400),
    labelLarge: style(14, 20, FontWeight.w600),
    labelMedium: style(13, 18, FontWeight.w500),
    labelSmall: style(12, 16, FontWeight.w500),
  ).apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
}
