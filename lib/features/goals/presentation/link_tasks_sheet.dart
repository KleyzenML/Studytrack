import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

/// Выбор задач для привязки к цели. Возвращает набор выбранных id
/// (null — лист закрыт без выбора).
Future<Set<String>?> showLinkTasksSheet(
  BuildContext context, {
  required List<LinkedTask> available,
  required Set<String> selected,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LinkTasksSheet(available: available, selected: selected),
  );
}

class _LinkTasksSheet extends StatefulWidget {
  const _LinkTasksSheet({required this.available, required this.selected});

  final List<LinkedTask> available;
  final Set<String> selected;

  @override
  State<_LinkTasksSheet> createState() => _LinkTasksSheetState();
}

class _LinkTasksSheetState extends State<_LinkTasksSheet> {
  late Set<String> _selected = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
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
            child: Text(l10n.goalLinkTasks, style: theme.textTheme.titleLarge),
          ),
          if (widget.available.isEmpty)
            Padding(
              padding: const EdgeInsets.all(StSpacing.screen),
              child: Text(
                l10n.goalLinkTasksEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final task in widget.available)
                    CheckboxListTile(
                      key: Key('link_task_${task.id}'),
                      value: _selected.contains(task.id),
                      title: Text(task.title),
                      onChanged: (on) => setState(() {
                        _selected = {
                          for (final id in _selected)
                            if (id != task.id) id,
                          if (on ?? false) task.id,
                        };
                      }),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              StSpacing.md,
              StSpacing.screen,
              StSpacing.lg,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('link_tasks_done'),
                onPressed: () => Navigator.of(context).pop(_selected),
                child: Text(l10n.goalLinkTasksDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
