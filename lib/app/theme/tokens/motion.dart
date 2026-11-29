import 'package:material_ui/material_ui.dart';

/// Длительности и кривая анимаций.
abstract final class StMotion {
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration transition = Duration(milliseconds: 250);
  static const Duration screen = Duration(milliseconds: 400);
  static const Curve curve = Curves.easeOutCubic;
}
