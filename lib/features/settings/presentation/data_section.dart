import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/core/backup/backup_format.dart';
import 'package:studytrack/core/backup/backup_providers.dart';
import 'package:studytrack/core/backup/backup_service.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';

/// Раздел «Данные и приватность»: копия, восстановление, удаление всего.
/// Всё делается вручную и только по явному действию пользователя.
class DataSection extends ConsumerStatefulWidget {
  const DataSection({super.key});

  @override
  ConsumerState<DataSection> createState() => _DataSectionState();
}

class _DataSectionState extends ConsumerState<DataSection> {
  bool _busy = false;

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirmLabel,
    String? cancelLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            key: const Key('data_dialog_cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel ?? l10n.dataCancel),
          ),
          FilledButton(
            key: const Key('data_dialog_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'studytrack-backup-${now.year}-${two(now.month)}-${two(now.day)}.json';
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _confirm(
      title: l10n.dataExportWarnTitle,
      body: l10n.dataExportWarnBody,
      confirmLabel: l10n.dataContinue,
    );
    if (!ok || !mounted) return;
    await _run(() async {
      try {
        final json = await ref.read(backupServiceProvider).exportJson();
        await ref.read(backupFilesProvider).shareBackup(
              json: json,
              fileName: _fileName(DateTime.now()),
            );
      } catch (_) {
        showMessageSnackBar(messenger, l10n.dataExportFailed);
      }
    });
  }

  String _problemText(AppLocalizations l10n, BackupProblem problem) =>
      switch (problem) {
        BackupProblem.notJson => l10n.dataProblemNotJson,
        BackupProblem.notBackup => l10n.dataProblemNotBackup,
        BackupProblem.unsupportedFormat => l10n.dataProblemUnsupported,
        BackupProblem.newerVersion => l10n.dataProblemNewer,
        BackupProblem.invalidData => l10n.dataProblemInvalid,
      };

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final localizations = MaterialLocalizations.of(context);
    await _run(() async {
      final String? json;
      try {
        json = await ref.read(backupFilesProvider).pickBackup();
      } catch (_) {
        showMessageSnackBar(messenger, l10n.dataRestoreFailed);
        return;
      }
      if (json == null || !mounted) return;

      final BackupPreview preview;
      try {
        preview = ref.read(backupServiceProvider).preview(json);
      } on BackupException catch (error) {
        showMessageSnackBar(messenger, _problemText(l10n, error.problem));
        return;
      } catch (_) {
        showMessageSnackBar(messenger, l10n.dataRestoreFailed);
        return;
      }

      final ok = await _confirm(
        title: l10n.dataRestoreConfirmTitle,
        body: l10n.dataRestoreConfirmBody(
          localizations.formatMediumDate(preview.exportedAt.toLocal()),
          preview.notes,
          preview.tasks,
          preview.journalEntries,
          preview.letters,
          preview.goals,
        ),
        confirmLabel: l10n.dataRestoreReplace,
      );
      if (!ok) return;

      try {
        await ref.read(backupServiceProvider).restore(json);
        showMessageSnackBar(messenger, l10n.dataRestored);
      } on BackupException catch (error) {
        showMessageSnackBar(messenger, _problemText(l10n, error.problem));
      } catch (_) {
        showMessageSnackBar(messenger, l10n.dataRestoreFailed);
      }
    });
  }

  Future<void> _deleteAll() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final first = await _confirm(
      title: l10n.dataDeleteConfirm1Title,
      body: l10n.dataDeleteConfirm1Body,
      confirmLabel: l10n.dataContinue,
      cancelLabel: l10n.dataDeleteKeep,
    );
    if (!first || !mounted) return;
    final second = await _confirm(
      title: l10n.dataDeleteConfirm2Title,
      body: l10n.dataDeleteConfirm2Body,
      confirmLabel: l10n.dataDeleteAll,
      cancelLabel: l10n.dataDeleteKeep,
    );
    if (!second || !mounted) return;
    await _run(() async {
      try {
        await ref.read(backupServiceProvider).deleteAll();
        showMessageSnackBar(messenger, l10n.dataDeleted);
      } catch (_) {
        showMessageSnackBar(messenger, l10n.dataRestoreFailed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return StCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            key: const Key('settings_backup_export'),
            leading: const Icon(Icons.ios_share_outlined),
            title: Text(l10n.dataExportTitle),
            subtitle: Text(l10n.dataExportSubtitle),
            enabled: !_busy,
            onTap: _export,
          ),
          ListTile(
            key: const Key('settings_backup_restore'),
            leading: const Icon(Icons.settings_backup_restore_outlined),
            title: Text(l10n.dataRestoreTitle),
            subtitle: Text(l10n.dataRestoreSubtitle),
            enabled: !_busy,
            onTap: _restore,
          ),
          ListTile(
            key: const Key('settings_delete_all'),
            leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
            title: Text(
              l10n.dataDeleteTitle,
              style: TextStyle(color: scheme.error),
            ),
            subtitle: Text(l10n.dataDeleteSubtitle),
            enabled: !_busy,
            onTap: _deleteAll,
          ),
        ],
      ),
    );
  }
}
