import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/presentation/task_formatting.dart';

/// Строка списка задач: отметка, название и мелкие сведения.
class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.today,
    required this.categoryName,
    required this.onTap,
    required this.onToggleDone,
    super.key,
  });

  final Task task;
  final LocalDate today;
  final String? categoryName;
  final VoidCallback onTap;

  /// Нажатие на кружок слева: выполнить или вернуть в работу.
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final closed = !task.isTodo;
    final due = task.dueDate;
    final minutes = task.dueMinutes;
    final dueText = due == null
        ? null
        : minutes == null
            ? formatDueDate(context, due, today)
            : '${formatDueDate(context, due, today)}, '
                '${formatMinutes(context, minutes)}';

    final rule = task.recurrence;
    final subtasks = task.subtasks;

    return StCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        StSpacing.xs,
        StSpacing.xs,
        StSpacing.lg,
        StSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            key: Key('task_toggle_${task.id}'),
            tooltip: task.isDone ? l10n.taskReopenTooltip : l10n.taskDoneTooltip,
            icon: Icon(
              task.isDone
                  ? Icons.check_circle_rounded
                  : task.isCancelled
                      ? Icons.cancel_outlined
                      : Icons.radio_button_unchecked_rounded,
              color: task.isDone ? scheme.primary : scheme.onSurfaceVariant,
            ),
            onPressed: onToggleDone,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: StSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      decoration: closed ? TextDecoration.lineThrough : null,
                      color: closed ? scheme.onSurfaceVariant : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (dueText != null ||
                      categoryName != null ||
                      subtasks.isNotEmpty ||
                      rule != null ||
                      (task.remindAt != null && task.isTodo) ||
                      task.priority == TaskPriority.high)
                    Padding(
                      padding: const EdgeInsets.only(top: StSpacing.xs),
                      child: Wrap(
                        spacing: StSpacing.md,
                        runSpacing: StSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (dueText != null) Text(dueText, style: muted),
                          if (categoryName != null)
                            Text(
                              categoryName!,
                              style: muted?.copyWith(color: scheme.secondary),
                            ),
                          if (subtasks.isNotEmpty)
                            Text(
                              l10n.taskSubtasksProgress(
                                task.doneSubtasks,
                                subtasks.length,
                              ),
                              style: muted,
                            ),
                          if (rule != null)
                            Icon(
                              Icons.repeat_rounded,
                              size: 16,
                              semanticLabel: l10n.taskRepeatsSemantics,
                              color: scheme.onSurfaceVariant,
                            ),
                          if (task.remindAt != null && task.isTodo)
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 16,
                              semanticLabel: l10n.taskHasReminderSemantics,
                              color: scheme.onSurfaceVariant,
                            ),
                          if (task.priority == TaskPriority.high)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.flag_rounded,
                                  size: 16,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  l10n.priorityHigh,
                                  style: muted?.copyWith(color: scheme.primary),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
