import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/features/notes/domain/note.dart';

/// Строка списка заметок.
class NoteTile extends StatelessWidget {
  const NoteTile({
    required this.note,
    required this.date,
    required this.categoryName,
    required this.onTap,
    required this.onTogglePin,
    super.key,
  });

  final Note note;

  /// Дата, которую показываем (изменения или создания — зависит от сортировки).
  final DateTime date;
  final String? categoryName;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;

  String _dateLabel(BuildContext context) {
    final local = date.toLocal();
    final now = DateTime.now();
    final material = MaterialLocalizations.of(context);
    return local.year == now.year
        ? material.formatShortMonthDay(local)
        : material.formatShortDate(local);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final headline = note.headline.isEmpty ? l10n.noteUntitled : note.headline;
    final snippet = note.snippet;

    return StCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        StSpacing.lg,
        StSpacing.md,
        StSpacing.xs,
        StSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: StSpacing.xs),
                  child: Text(
                    headline,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              IconButton(
                tooltip: note.isPinned ? l10n.noteUnpin : l10n.notePin,
                icon: Icon(
                  note.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: note.isPinned
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
                onPressed: onTogglePin,
              ),
            ],
          ),
          if (snippet.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: StSpacing.md),
              child: Text(
                snippet,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(height: StSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(right: StSpacing.md),
            child: Wrap(
              spacing: StSpacing.md,
              runSpacing: StSpacing.xs,
              children: [
                Text(_dateLabel(context), style: muted),
                if (categoryName != null)
                  Text(
                    categoryName!,
                    style: muted?.copyWith(color: scheme.secondary),
                  ),
                for (final tag in note.tags)
                  Text(
                    '#${tag.name}',
                    style: muted?.copyWith(color: scheme.primary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
