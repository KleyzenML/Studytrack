import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/radii.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/note_query.dart';
import 'package:studytrack/features/notes/presentation/note_tile.dart';
import 'package:studytrack/features/notes/presentation/notes_filter_sheet.dart';
import 'package:studytrack/features/notes/presentation/notes_providers.dart';

/// Вкладка «Заметки»: поиск, фильтры, список, быстрое создание.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();

  /// Заметки, которые только что смахнули. Виджет Dismissible обязан
  /// исчезнуть из дерева сразу, а база обновится чуть позже, поэтому
  /// прячем такие заметки сами.
  final _pendingDelete = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openEditor([String? id]) {
    unawaited(
      context.push(id == null ? AppRoutes.noteNew : AppRoutes.noteEdit(id)),
    );
  }

  Future<void> _delete(Note note) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(notesRepositoryProvider);

    setState(() => _pendingDelete.add(note.id));
    try {
      await repository.softDelete(note.id);
    } catch (_) {
      if (mounted) setState(() => _pendingDelete.remove(note.id));
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }

    showUndoSnackBar(
      messenger,
      message: l10n.noteDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () {
        if (mounted) setState(() => _pendingDelete.remove(note.id));
        unawaited(repository.restore(note.id));
      },
    );
  }

  void _clearEverything() {
    _searchController.clear();
    ref.read(noteFilterProvider.notifier).clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final filter = ref.watch(effectiveNoteFilterProvider);
    final visible = ref.watch(visibleNotesProvider);
    final categories =
        ref.watch(noteCategoriesProvider).value ?? const <NoteCategory>[];
    final categoryNames = {for (final c in categories) c.id: c.name};
    final filtersChanged =
        filter.isActive || filter.sort != NoteSortOrder.updated;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.notesNewAction,
        onPressed: _openEditor,
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              StSpacing.sm,
              StSpacing.screen,
              StSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('notes_search_field'),
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      ref.read(noteFilterProvider.notifier).setQuery(value);
                      setState(() {}); // показать/скрыть кнопку очистки
                    },
                    decoration: InputDecoration(
                      hintText: l10n.notesSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.notesSearchClear,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(noteFilterProvider.notifier)
                                    .setQuery('');
                                setState(() {});
                              },
                            ),
                      filled: true,
                      fillColor: scheme.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: StSpacing.md,
                      ),
                      border: const OutlineInputBorder(
                        borderRadius: StRadii.mdAll,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: StSpacing.sm),
                IconButton.filledTonal(
                  tooltip: l10n.notesFilterTooltip,
                  icon: Badge(
                    isLabelVisible: filtersChanged,
                    child: const Icon(Icons.tune_rounded),
                  ),
                  onPressed: () => unawaited(showNotesFilterSheet(context)),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => StErrorState(
                message: l10n.notesLoadError,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(allNotesProvider),
              ),
              data: (allVisible) {
                final notes = allVisible
                    .where((note) => !_pendingDelete.contains(note.id))
                    .toList();

                if (notes.isEmpty) {
                  final searching = filter.hasQuery || filter.isActive;
                  return searching
                      ? StEmptyState(
                          icon: Icons.search_off_rounded,
                          title: l10n.notesNoResultsTitle,
                          message: l10n.notesNoResultsMessage,
                          actionLabel: l10n.notesClearFilters,
                          onAction: _clearEverything,
                        )
                      : StEmptyState(
                          icon: Icons.sticky_note_2_rounded,
                          title: l10n.notesEmptyTitle,
                          message: l10n.notesEmptyMessage,
                          actionLabel: l10n.notesNewAction,
                          onAction: _openEditor,
                        );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    StSpacing.screen,
                    0,
                    StSpacing.screen,
                    96, // место под кнопку «+»
                  ),
                  itemCount: notes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: StSpacing.md),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Dismissible(
                      key: ValueKey(note.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => unawaited(_delete(note)),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: StSpacing.xl),
                        decoration: BoxDecoration(
                          color: scheme.error,
                          borderRadius: StRadii.lgAll,
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.onError,
                        ),
                      ),
                      child: NoteTile(
                        note: note,
                        date: filter.sort == NoteSortOrder.created
                            ? note.createdAt
                            : note.updatedAt,
                        categoryName: categoryNames[note.categoryId],
                        onTap: () => _openEditor(note.id),
                        onTogglePin: () => unawaited(
                          ref.read(notesRepositoryProvider).setPinned(
                                note.id,
                                pinned: !note.isPinned,
                              ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
