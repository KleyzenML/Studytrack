import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_formatting.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/features/analytics/presentation/widgets/tracker_editor_sheet.dart';

/// Какие показатели отслеживать: включить, выключить, создать свой.
class TrackersScreen extends ConsumerWidget {
  const TrackersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trackers = ref.watch(trackersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsManage)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('analytics_new_tracker'),
        heroTag: null,
        onPressed: () => unawaited(showTrackerEditorSheet(context)),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.trackerNewAction),
      ),
      body: trackers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => StErrorState(
          message: l10n.analyticsLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(trackersProvider),
        ),
        data: (all) => ListView(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.screen,
            StSpacing.md,
            StSpacing.screen,
            96,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: StSpacing.md),
              child: Text(
                l10n.trackersHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            for (final tracker in all)
              Padding(
                padding: const EdgeInsets.only(bottom: StSpacing.sm),
                child: _TrackerRow(tracker: tracker),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackerRow extends ConsumerWidget {
  const _TrackerRow({required this.tracker});

  final Tracker tracker;

  String _typeLabel(AppLocalizations l10n) => switch (tracker.type) {
        TrackerType.number => l10n.trackerTypeNumber,
        TrackerType.scale => l10n.trackerTypeScale,
        TrackerType.duration => l10n.trackerTypeDuration,
        TrackerType.boolean => l10n.trackerTypeBoolean,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.lg,
          StSpacing.xs,
          StSpacing.sm,
          StSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trackerName(l10n, tracker),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    _typeLabel(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!tracker.isBuiltin)
              IconButton(
                key: Key('tracker_edit_${tracker.id}'),
                tooltip: l10n.trackerEditTitle,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => unawaited(
                  showTrackerEditorSheet(context, tracker: tracker),
                ),
              ),
            Switch(
              key: Key('tracker_switch_${tracker.id}'),
              value: tracker.isActive,
              onChanged: (value) async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await ref
                      .read(analyticsRepositoryProvider)
                      .setActive(tracker.id, active: value);
                } catch (_) {
                  showMessageSnackBar(messenger, l10n.analyticsSaveFailed);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
