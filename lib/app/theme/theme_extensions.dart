import 'package:material_ui/material_ui.dart';

/// Дополнительные цвета, которых нет в стандартной ColorScheme.
/// Использование: `Theme.of(context).extension<StExtras>()!`
/// или короче `context.stExtras`.
@immutable
class StExtras extends ThemeExtension<StExtras> {
  const StExtras({required this.success, required this.warning});

  final Color success;
  final Color warning;

  static const StExtras light = StExtras(
    success: Color(0xFF3F7550),
    warning: Color(0xFF8A6410),
  );

  static const StExtras dark = StExtras(
    success: Color(0xFF8DBB99),
    warning: Color(0xFFD8B05A),
  );

  @override
  StExtras copyWith({Color? success, Color? warning}) {
    return StExtras(
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  StExtras lerp(ThemeExtension<StExtras>? other, double t) {
    if (other is! StExtras) return this;
    return StExtras(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension StThemeContext on BuildContext {
  StExtras get stExtras => Theme.of(this).extension<StExtras>()!;
}
