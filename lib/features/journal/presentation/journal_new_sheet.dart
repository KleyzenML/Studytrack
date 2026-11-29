import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_query.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';

/// Предлагает выбрать вид записи и открывает редактор на день [date].
/// Если на этот день итоги уже есть (их может быть только одни), открывает их.
Future<void> startNewJournalEntry(
  BuildContext context,
  WidgetRef ref,
  LocalDate date,
) async {
  final mode = await showModalBottomSheet<JournalMode>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _NewEntrySheet(),
  );
  if (mode == null || !context.mounted) return;

  if (mode == JournalMode.structured) {
    final entries = ref.read(allJournalEntriesProvider).value ??
        const <JournalEntry>[];
    final existing = structuredEntryOn(entries, date);
    if (existing != null) {
      unawaited(context.push(AppRoutes.journalEntry(existing.id)));
      return;
    }
  }
  unawaited(context.push(AppRoutes.journalNew(mode, date)));
}

class _NewEntrySheet extends StatelessWidget {
  const _NewEntrySheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('journal_new_free'),
            leading: const Icon(Icons.edit_note_rounded),
            title: Text(l10n.journalNewFree),
            subtitle: Text(l10n.journalNewFreeHint),
            onTap: () => Navigator.of(context).pop(JournalMode.free),
          ),
          ListTile(
            key: const Key('journal_new_structured'),
            leading: const Icon(Icons.checklist_rounded),
            title: Text(l10n.journalNewStructured),
            subtitle: Text(l10n.journalNewStructuredHint),
            onTap: () => Navigator.of(context).pop(JournalMode.structured),
          ),
        ],
      ),
    );
  }
}
