import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/theme/theme_extensions.dart';
import 'package:studytrack/app/theme/tokens/colors.dart';

/// Контраст по WCAG: от 1 до 21. Для обычного текста нужно не меньше 4.5.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const textMin = 4.5;
  const nonTextMin = 3.0;

  void checkScheme(String name, ColorScheme s, StExtras extras) {
    group('контраст: $name', () {
      final textPairs = <String, (Color, Color)>{
        'текст на фоне': (s.onSurface, s.surface),
        'второстепенный текст на фоне': (s.onSurfaceVariant, s.surface),
        'текст на карточке': (s.onSurface, s.surfaceContainerLow),
        'второстепенный текст на карточке':
            (s.onSurfaceVariant, s.surfaceContainerLow),
        'текст на главной кнопке': (s.onPrimary, s.primary),
        'акцент как цвет текста на фоне': (s.primary, s.surface),
        'текст на контейнере акцента':
            (s.onPrimaryContainer, s.primaryContainer),
        'текст на втором акценте': (s.onSecondary, s.secondary),
        'текст на контейнере второго акцента':
            (s.onSecondaryContainer, s.secondaryContainer),
        'текст на цвете ошибки': (s.onError, s.error),
        'цвет успеха на фоне': (extras.success, s.surface),
        'цвет предупреждения на фоне': (extras.warning, s.surface),
      };

      textPairs.forEach((label, pair) {
        test(label, () {
          expect(
            contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(textMin),
            reason: '$name: $label',
          );
        });
      });

      test('границы элементов видны (не менее 3:1)', () {
        expect(
          contrast(s.outline, s.surface),
          greaterThanOrEqualTo(nonTextMin),
        );
      });
    });
  }

  checkScheme('светлая тема', stLightColorScheme, StExtras.light);
  checkScheme('тёмная тема', stDarkColorScheme, StExtras.dark);

  test('тёмный фон не чисто чёрный', () {
    expect(stDarkColorScheme.surface, isNot(const Color(0xFF000000)));
  });
}
