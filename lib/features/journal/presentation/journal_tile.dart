import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/presentation/journal_formatting.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';

/// Карточка записи в списке и в календаре.
class JournalTile extends StatelessWidget {
  const JournalTile({required this.entry, required this.onTap, super.key});

  final JournalEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final headline = entryHeadline(entry, l10n);
    final preview = entryPreview(entry);
    final mood = entry.scaleFor(StructuredQuestion.feel);
    final energy = entry.scaleFor(StructuredQuestion.energy);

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
                  if (entry.isStructured) ...[
                    Icon(
                      Icons.checklist_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: StSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: StSpacing.sm),
                  Text(
                    formatMinutes(context, entry.when.minutes),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: StSpacing.xs),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (mood != null || energy != null) ...[
                const SizedBox(height: StSpacing.sm),
                Wrap(
                  spacing: StSpacing.sm,
                  children: [
                    if (mood != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(l10n.journalMoodShort(mood)),
                      ),
                    if (energy != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(l10n.journalEnergyShort(energy)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
