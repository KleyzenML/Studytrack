import 'package:material_ui/material_ui.dart';

/// Столбчатый график за период. Столбики растут от нуля, пустой день —
/// маленькая отметка на линии. Рисуется сам, без сторонних пакетов.
class TrackerChart extends StatelessWidget {
  const TrackerChart({
    required this.values,
    required this.labels,
    required this.maxAxis,
    required this.semanticsLabel,
    this.average,
    this.compact = false,
    super.key,
  }) : assert(values.length == labels.length, 'подпись на каждый день');

  /// Значение на каждый день периода; null — записи нет.
  final List<double?> values;

  /// Подпись под столбиком; null — без подписи.
  final List<String?> labels;
  final double maxAxis;
  final double? average;

  /// Маленький вариант для карточек: без подписей.
  final bool compact;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
        );
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: compact ? 44 : 180,
          width: double.infinity,
          child: CustomPaint(
            painter: _ChartPainter(
              values: values,
              labels: compact ? const [] : labels,
              maxAxis: maxAxis <= 0 ? 1 : maxAxis,
              average: average,
              barColor: scheme.primary,
              emptyColor: scheme.outlineVariant,
              averageColor: scheme.onSurfaceVariant,
              textStyle: textStyle,
              compact: compact,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.values,
    required this.labels,
    required this.maxAxis,
    required this.average,
    required this.barColor,
    required this.emptyColor,
    required this.averageColor,
    required this.textStyle,
    required this.compact,
  });

  final List<double?> values;
  final List<String?> labels;
  final double maxAxis;
  final double? average;
  final Color barColor;
  final Color emptyColor;
  final Color averageColor;
  final TextStyle? textStyle;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final labelHeight = compact ? 0.0 : 20.0;
    final chartHeight = size.height - labelHeight;
    final slot = size.width / values.length;
    final barWidth = (slot * 0.62).clamp(2.0, 28.0).toDouble();

    final basePaint = Paint()
      ..color = emptyColor
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      basePaint,
    );

    final barPaint = Paint()..color = barColor;
    final dotPaint = Paint()..color = emptyColor;

    for (var i = 0; i < values.length; i++) {
      final centerX = slot * i + slot / 2;
      final value = values[i];
      if (value == null) {
        canvas.drawCircle(Offset(centerX, chartHeight - 1.5), 1.5, dotPaint);
      } else {
        final ratio = (value / maxAxis).clamp(0.0, 1.0);
        var height = chartHeight * ratio;
        if (value > 0 && height < 2) height = 2;
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(centerX - barWidth / 2, chartHeight - height, barWidth, height),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        );
        canvas.drawRRect(rect, barPaint);
      }

      if (i < labels.length && labels[i] != null) {
        final painter = TextPainter(
          text: TextSpan(text: labels[i], style: textStyle),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(maxWidth: slot * 3);
        painter.paint(
          canvas,
          Offset(centerX - painter.width / 2, chartHeight + 4),
        );
      }
    }

    final avg = average;
    if (avg != null && !compact) {
      final y = chartHeight - chartHeight * (avg / maxAxis).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = averageColor
        ..strokeWidth = 1.2;
      const dash = 5.0;
      const gap = 4.0;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + dash > size.width ? size.width : x + dash, y),
          paint,
        );
        x += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.values != values ||
      old.labels != labels ||
      old.maxAxis != maxAxis ||
      old.average != average ||
      old.barColor != barColor ||
      old.compact != compact;
}
