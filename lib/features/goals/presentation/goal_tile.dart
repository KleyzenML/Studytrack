import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';
import 'package:studytrack/features/goals/presentation/goal_formatting.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';

/// Карточка цели: название, срок, прогресс.
class GoalTile extends StatelessWidget {
  const GoalTile({
    required this.goal,
    required this.today,
    required this.onTap,
    super.key,
  });

  final Goal goal;
  final LocalDate today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final progress = goalProgress(goal);
    final overdue = isGoalOverdue(goal, today);
    final total = goal.milestones.length;
    final done = goal.milestones.where((m) => m.isDone).length;
    final deadline = goal.deadline;
    final muted = goal.status == GoalStatus.paused ||
        goal.status == GoalStatus.cancelled;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (goal.status == GoalStatus.achieved) ...[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: StSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      goal.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: muted ? scheme.onSurfaceVariant : null,
                        decoration: goal.status == GoalStatus.cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: StSpacing.sm),
                  Text(
                    '$progress%',
                    key: Key('goal_progress_${goal.id}'),
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: StSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: StSpacing.sm),
              Wrap(
                spacing: StSpacing.md,
                runSpacing: StSpacing.xs,
                children: [
                  if (goal.status != GoalStatus.active)
                    Text(
                      statusLabel(l10n, goal.status),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (total > 0)
                    Text(
                      l10n.goalStepsProgress(done, total),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (deadline != null)
                    Text(
                      overdue
                          ? '${l10n.goalOverdue} · '
                              '${formatDueDate(context, deadline, today)}'
                          : l10n.goalDeadlineDue(
                              formatDueDate(context, deadline, today),
                            ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: overdue
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
