import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/presentation/task_formatting.dart';

/// Выбранное время и длительность. null в полях — «убрать».
class PlanSlotChoice {
  const PlanSlotChoice({required this.dueMinutes, required this.durationMin});

  final int? dueMinutes;
  final int? durationMin;
}

const List<int> kDurationOptions = [15, 30, 45, 60, 90, 120];

Future<PlanSlotChoice?> showPlanTimeSheet(
  BuildContext context, {
  required Task task,
}) {
  return showModalBottomSheet<PlanSlotChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => PlanTimeSheet(task: task),
  );
}

/// Выбор времени и длительности задачи для плана дня (MVP: диалогом,
/// без перетаскивания по сетке).
class PlanTimeSheet extends StatefulWidget {
  const PlanTimeSheet({required this.task, super.key});

  final Task task;

  @override
  State<PlanTimeSheet> createState() => _PlanTimeSheetState();
}

class _PlanTimeSheetState extends State<PlanTimeSheet> {
  late int? _minutes = widget.task.dueMinutes;
  late int? _duration = widget.task.plannedDurationMin;

  Future<void> _pickTime() async {
    final current = _minutes ?? 9 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() => _minutes = picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.screen,
          0,
          StSpacing.screen,
          StSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.task.title,
              style: theme.textTheme.titleLarge,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: StSpacing.md),
            ListTile(
              key: const Key('plan_time_row'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_rounded),
              title: Text(l10n.taskTimeLabel),
              subtitle: Text(
                _minutes == null
                    ? l10n.taskNotSet
                    : formatMinutes(context, _minutes!),
              ),
              onTap: () => unawaited(_pickTime()),
            ),
            const SizedBox(height: StSpacing.sm),
            Text(
              l10n.taskDurationLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: StSpacing.sm),
            Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l10n.taskNotSet),
                  selected: _duration == null,
                  onSelected: (_) => setState(() => _duration = null),
                ),
                for (final option in kDurationOptions)
                  ChoiceChip(
                    key: Key('plan_duration_$option'),
                    label: Text(formatDuration(l10n, option)),
                    selected: _duration == option,
                    onSelected: (_) => setState(() => _duration = option),
                  ),
              ],
            ),
            const SizedBox(height: StSpacing.xl),
            Row(
              children: [
                if (widget.task.dueMinutes != null)
                  TextButton(
                    key: const Key('plan_clear_time'),
                    onPressed: () => Navigator.of(context).pop(
                      const PlanSlotChoice(dueMinutes: null, durationMin: null),
                    ),
                    child: Text(l10n.plannerClearSlot),
                  ),
                const Spacer(),
                FilledButton(
                  key: const Key('plan_save_slot'),
                  onPressed: () => Navigator.of(context).pop(
                    PlanSlotChoice(dueMinutes: _minutes, durationMin: _duration),
                  ),
                  child: Text(l10n.actionSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
