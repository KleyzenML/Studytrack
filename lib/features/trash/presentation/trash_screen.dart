import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/constants/retention.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/trash/domain/trash_item.dart';
import 'package:studytrack/features/trash/presentation/trash_providers.dart';

/// Корзина: всё удалённое за последние 30 дней.
class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(trashItemsProvider);
    final hasItems = items.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuTrash),
        actions: [
          if (hasItems)
            IconButton(
              key: const Key('trash_empty_button'),
              tooltip: l10n.trashEmptyAction,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => unawaited(_confirmEmpty(context, ref)),
            ),
        ],
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => StErrorState(
          message: l10n.trashLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(trashItemsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return StEmptyState(
              icon: Icons.delete_outline_rounded,
              title: l10n.trashEmptyTitle,
              message: l10n.trashEmptyMessage(kDeletedRetention.inDays),
            );
          }
          final now = ref.watch(trashClockProvider)();
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              StSpacing.md,
              StSpacing.screen,
              StSpacing.xl,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: StSpacing.md),
                child: Text(
                  l10n.trashHint(kDeletedRetention.inDays),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              for (final item in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: StSpacing.sm),
                  child: _TrashTile(item: item, now: now),
                ),
            ],
          );
        },
      ),
    );
  }

  static Future<void> _confirmEmpty(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trashEmptyConfirmTitle),
        content: Text(l10n.trashEmptyConfirmBody),
        actions: [
          TextButton(
            key: const Key('trash_dialog_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('trash_dialog_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.trashDeleteForever),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(trashRepositoryProvider).emptyTrash();
      showMessageSnackBar(messenger, l10n.trashEmptied);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.trashActionFailed);
    }
  }
}

class _TrashTile extends ConsumerWidget {
  const _TrashTile({required this.item, required this.now});

  final TrashItem item;
  final DateTime now;

  static IconData _icon(TrashKind kind) => switch (kind) {
        TrashKind.note => Icons.sticky_note_2_outlined,
        TrashKind.task => Icons.check_circle_outline_rounded,
        TrashKind.journal => Icons.menu_book_outlined,
        TrashKind.goal => Icons.flag_outlined,
        TrashKind.achievement => Icons.emoji_events_outlined,
      };

  static String _kindLabel(AppLocalizations l10n, TrashKind kind) =>
      switch (kind) {
        TrashKind.note => l10n.trashKindNote,
        TrashKind.task => l10n.trashKindTask,
        TrashKind.journal => l10n.trashKindJournal,
        TrashKind.goal => l10n.trashKindGoal,
        TrashKind.achievement => l10n.trashKindAchievement,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = item.daysLeft(now, kDeletedRetention);
    final title = item.title.isEmpty ? l10n.trashUntitled : item.title;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.lg,
          StSpacing.sm,
          StSpacing.sm,
          StSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(_icon(item.kind), color: scheme.onSurfaceVariant),
            const SizedBox(width: StSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: StSpacing.xs),
                  Text(
                    '${_kindLabel(l10n, item.kind)} · ${l10n.trashDaysLeft(days)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('trash_restore_${item.key}'),
              tooltip: l10n.trashRestore,
              icon: const Icon(Icons.restore_rounded),
              onPressed: () => unawaited(_restore(context, ref)),
            ),
            IconButton(
              key: Key('trash_delete_${item.key}'),
              tooltip: l10n.trashDeleteForever,
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: () => unawaited(_deleteForever(context, ref)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result =
          await ref.read(trashRepositoryProvider).restore(item.kind, item.id);
      showMessageSnackBar(
        messenger,
        switch (result) {
          RestoreResult.restored => l10n.trashRestored,
          RestoreResult.notFound => l10n.trashNotFound,
          RestoreResult.structuredDayTaken => l10n.trashDayTaken,
          RestoreResult.parentDeleted => l10n.trashParentDeleted,
        },
      );
    } catch (_) {
      showMessageSnackBar(messenger, l10n.trashActionFailed);
    }
  }

  Future<void> _deleteForever(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trashDeleteConfirmTitle),
        content: Text(l10n.trashDeleteConfirmBody),
        actions: [
          TextButton(
            key: const Key('trash_dialog_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('trash_dialog_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.trashDeleteForever),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(trashRepositoryProvider)
          .deleteForever(item.kind, item.id);
      showMessageSnackBar(messenger, l10n.trashDeletedForever);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.trashActionFailed);
    }
  }
}
