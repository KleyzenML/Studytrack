import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/shared/models/recurrence.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';

/// Результат выбора повторения. Отдельный класс, чтобы отличить
/// «выбрали „не повторять“» (rule == null) от «закрыли лист».
class RecurrenceChoice {
  const RecurrenceChoice(this.rule);

  final Recurrence? rule;
}

Future<RecurrenceChoice?> showRecurrenceSheet(
  BuildContext context, {
  required Recurrence? current,
}) {
  return showModalBottomSheet<RecurrenceChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => RecurrenceSheet(current: current),
  );
}

class RecurrenceSheet extends StatefulWidget {
  const RecurrenceSheet({required this.current, super.key});

  final Recurrence? current;

  @override
  State<RecurrenceSheet> createState() => _RecurrenceSheetState();
}

class _RecurrenceSheetState extends State<RecurrenceSheet> {
  /// null — «не повторять».
  late RecurrenceType? _type = widget.current?.type;
  late Set<int> _weekdays = {...?widget.current?.weekdays};

  /// RadioGroup работает с обычными значениями: 0 — «не повторять».
  static int _code(RecurrenceType? type) => type == null ? 0 : type.index + 1;

  static RecurrenceType? _fromCode(int code) =>
      code == 0 ? null : RecurrenceType.values[code - 1];

  bool get _valid =>
      _type != RecurrenceType.weekdays || _weekdays.isNotEmpty;

  void _apply() {
    final type = _type;
    if (type == null) {
      Navigator.of(context).pop(const RecurrenceChoice(null));
      return;
    }
    // Служебные поля (spawnedId и т.п.) репозиторий сохранит сам.
    Navigator.of(context).pop(
      RecurrenceChoice(
        Recurrence(
          type: type,
          weekdays: type == RecurrenceType.weekdays ? _weekdays : const {},
          dayOfMonth: type == RecurrenceType.monthly
              ? widget.current?.dayOfMonth
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget option(String label, RecurrenceType? value) {
      return RadioListTile<int>(
        value: _code(value),
        title: Text(label),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: StSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.screen,
                0,
                StSpacing.screen,
                StSpacing.sm,
              ),
              child: Text(
                l10n.taskRepeatLabel,
                style: theme.textTheme.titleLarge,
              ),
            ),
            RadioGroup<int>(
              groupValue: _code(_type),
              onChanged: (code) {
                if (code != null) setState(() => _type = _fromCode(code));
              },
              child: Column(
                children: [
                  option(l10n.repeatNone, null),
                  option(l10n.repeatDaily, RecurrenceType.daily),
                  option(l10n.repeatWeekly, RecurrenceType.weekly),
                  option(l10n.repeatMonthly, RecurrenceType.monthly),
                  option(l10n.repeatWeekdays, RecurrenceType.weekdays),
                ],
              ),
            ),
            if (_type == RecurrenceType.weekdays)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StSpacing.screen,
                  vertical: StSpacing.sm,
                ),
                child: Wrap(
                  spacing: StSpacing.sm,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      FilterChip(
                        label: Text(weekdayShort(l10n, day)),
                        selected: _weekdays.contains(day),
                        onSelected: (on) => setState(() {
                          // Новый набор, а не правка старого: так состояние
                          // не делится с исходным правилом.
                          _weekdays = {
                            for (final d in _weekdays)
                              if (d != day) d,
                            if (on) day,
                          };
                        }),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.screen,
                StSpacing.sm,
                StSpacing.screen,
                0,
              ),
              child: Text(
                l10n.repeatExplanation,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.screen,
                StSpacing.lg,
                StSpacing.screen,
                0,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _valid ? _apply : null,
                  child: Text(l10n.actionDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
