import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/radii.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/presentation/journal_new_sheet.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';
import 'package:studytrack/features/journal/presentation/journal_tile.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Вкладка «Дневник»: поиск, список записей по дням, календарь.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _searchController = TextEditingController();

  /// Записи, которые только что смахнули: Dismissible должен исчезнуть
  /// из дерева сразу, а база обновится чуть позже.
  final _pendingDelete = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _delete(JournalEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(journalRepositoryProvider);

    setState(() => _pendingDelete.add(entry.id));
    try {
      await repository.softDelete(entry.id);
    } catch (_) {
      if (mounted) setState(() => _pendingDelete.remove(entry.id));
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }

    showUndoSnackBar(
      messenger,
      message: l10n.journalEntryDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () => unawaited(_restore(entry.id, messenger, l10n)),
    );
  }

  Future<void> _restore(
    String id,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    final ok = await ref.read(journalRepositoryProvider).restore(id);
    if (!mounted) return;
    if (ok) {
      setState(() => _pendingDelete.remove(id));
    } else {
      showMessageSnackBar(messenger, l10n.journalRestoreBlocked);
    }
  }

  void _setQuery(String value) {
    ref.read(journalQueryProvider.notifier).set(value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final query = ref.watch(journalQueryProvider);
    final visible = ref.watch(visibleJournalProvider);
    final today = ref.watch(todayProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.journalNewAction,
        onPressed: () => unawaited(startNewJournalEntry(context, ref, today)),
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
                    key: const Key('journal_search_field'),
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: _setQuery,
                    decoration: InputDecoration(
                      hintText: l10n.journalSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.journalSearchClear,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                _setQuery('');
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
                  key: const Key('open_journal_calendar'),
                  tooltip: l10n.journalCalendarTooltip,
                  icon: const Icon(Icons.calendar_month_rounded),
                  onPressed: () =>
                      unawaited(context.push(AppRoutes.journalCalendar)),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => StErrorState(
                message: l10n.journalLoadError,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(allJournalEntriesProvider),
              ),
              data: (all) {
                final entries =
                    all.where((e) => !_pendingDelete.contains(e.id)).toList();

                if (entries.isEmpty) {
                  return query.trim().isNotEmpty
                      ? StEmptyState(
                          icon: Icons.search_off_rounded,
                          title: l10n.journalNoResultsTitle,
                          message: l10n.journalNoResultsMessage,
                          actionLabel: l10n.journalSearchClear,
                          onAction: () {
                            _searchController.clear();
                            _setQuery('');
                          },
                        )
                      : StEmptyState(
                          icon: Icons.menu_book_rounded,
                          title: l10n.journalEmptyTitle,
                          message: l10n.journalEmptyMessage,
                          actionLabel: l10n.journalNewAction,
                          onAction: () => unawaited(
                            startNewJournalEntry(context, ref, today),
                          ),
                        );
                }

                // Плоский список: перед первой записью каждого дня — заголовок.
                final rows = <Object>[];
                LocalDate? lastDay;
                for (final entry in entries) {
                  if (entry.date != lastDay) {
                    rows.add(entry.date);
                    lastDay = entry.date;
                  }
                  rows.add(entry);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    StSpacing.screen,
                    0,
                    StSpacing.screen,
                    96, // место под кнопку «+»
                  ),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    if (row is LocalDate) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          top: StSpacing.md,
                          bottom: StSpacing.sm,
                        ),
                        child: Text(
                          formatDueDate(context, row, today),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    final entry = row as JournalEntry;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: StSpacing.sm),
                      child: Dismissible(
                        key: ValueKey(entry.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => unawaited(_delete(entry)),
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
                        child: JournalTile(
                          entry: entry,
                          onTap: () => unawaited(
                            context.push(AppRoutes.journalEntry(entry.id)),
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
