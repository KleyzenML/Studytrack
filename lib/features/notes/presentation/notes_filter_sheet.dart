import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_section_header.dart';
import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/note_query.dart';
import 'package:studytrack/features/notes/presentation/category_sheet.dart';
import 'package:studytrack/features/notes/presentation/notes_providers.dart';

Future<void> showNotesFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const NotesFilterSheet(),
  );
}

/// Сортировка, категория и тег. Выбор применяется сразу.
class NotesFilterSheet extends ConsumerWidget {
  const NotesFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(effectiveNoteFilterProvider);
    final controller = ref.read(noteFilterProvider.notifier);
    final categories =
        ref.watch(noteCategoriesProvider).value ?? const <NoteCategory>[];
    final tags = ref.watch(availableTagsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.screen,
          0,
          StSpacing.screen,
          StSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: StSpacing.lg),
              child: Text(
                l10n.notesFilterTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            StSectionHeader(l10n.notesSortSection),
            Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l10n.notesSortUpdated),
                  selected: filter.sort == NoteSortOrder.updated,
                  onSelected: (_) => controller.setSort(NoteSortOrder.updated),
                ),
                ChoiceChip(
                  label: Text(l10n.notesSortCreated),
                  selected: filter.sort == NoteSortOrder.created,
                  onSelected: (_) => controller.setSort(NoteSortOrder.created),
                ),
              ],
            ),
            const SizedBox(height: StSpacing.xl),
            StSectionHeader(l10n.notesCategorySection),
            Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l10n.notesFilterAll),
                  selected: filter.categoryId == null,
                  onSelected: (_) => controller.setCategory(null),
                ),
                for (final category in categories)
                  ChoiceChip(
                    label: Text(category.name),
                    selected: filter.categoryId == category.id,
                    onSelected: (_) => controller.setCategory(category.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.notesManageCategories),
                  onPressed: () => unawaited(
                    showCategorySheet(context, selectable: false),
                  ),
                ),
              ],
            ),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: StSpacing.xl),
              StSectionHeader(l10n.notesTagSection),
              Wrap(
                spacing: StSpacing.sm,
                runSpacing: StSpacing.sm,
                children: [
                  for (final tag in tags)
                    ChoiceChip(
                      label: Text('#${tag.name}'),
                      selected: filter.tagId == tag.id,
                      onSelected: (selected) =>
                          controller.setTag(selected ? tag.id : null),
                    ),
                ],
              ),
            ],
            if (filter.isActive) ...[
              const SizedBox(height: StSpacing.xl),
              TextButton.icon(
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: Text(l10n.notesClearFilters),
                onPressed: () {
                  controller
                    ..setCategory(null)
                    ..setTag(null);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
