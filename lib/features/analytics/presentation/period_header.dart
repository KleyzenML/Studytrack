import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/features/analytics/domain/analytics_logic.dart';

/// Подпись периода: «10 нояб. – 16 нояб.» для недели, «ноябрь 2026» для месяца.
String periodLabel(BuildContext context, PeriodKind kind, DateRange range) {
  final material = MaterialLocalizations.of(context);
  switch (kind) {
    case PeriodKind.week:
      return '${material.formatShortMonthDay(range.start.toDateTime())} – '
          '${material.formatShortMonthDay(range.end.toDateTime())}';
    case PeriodKind.month:
      return material.formatMonthYear(range.start.toDateTime());
  }
}

/// Стрелки «назад / вперёд» вокруг подписи периода.
class PeriodHeader extends StatelessWidget {
  const PeriodHeader({
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.previousTooltip,
    required this.nextTooltip,
    super.key,
  });

  final String label;
  final VoidCallback onPrevious;

  /// null — вперёд нельзя (дальше будущее).
  final VoidCallback? onNext;
  final String previousTooltip;
  final String nextTooltip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          key: const Key('period_previous'),
          tooltip: previousTooltip,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            label,
            key: const Key('period_label'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          key: const Key('period_next'),
          tooltip: nextTooltip,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: onNext,
        ),
        const SizedBox(width: StSpacing.xs),
      ],
    );
  }
}
