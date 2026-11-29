import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';

/// Создание своего показателя или правка существующего ([tracker]).
Future<void> showTrackerEditorSheet(BuildContext context, {Tracker? tracker}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TrackerEditorSheet(tracker: tracker),
  );
}

class TrackerEditorSheet extends ConsumerStatefulWidget {
  const TrackerEditorSheet({this.tracker, super.key});

  final Tracker? tracker;

  @override
  ConsumerState<TrackerEditorSheet> createState() => _TrackerEditorSheetState();
}

class _TrackerEditorSheetState extends ConsumerState<TrackerEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _unit;
  late final TextEditingController _min;
  late final TextEditingController _max;
  late TrackerType _type;
  String? _error;
  bool _busy = false;

  bool get _editing => widget.tracker != null;

  static String _fmt(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.round().toString() : v.toString();
  }

  @override
  void initState() {
    super.initState();
    final t = widget.tracker;
    _type = t?.type ?? TrackerType.number;
    _name = TextEditingController(text: t?.name ?? '');
    _unit = TextEditingController(text: t?.unit ?? '');
    _min = TextEditingController(text: _fmt(t?.minValue));
    _max = TextEditingController(text: _fmt(t?.maxValue));
    if (!_editing) _applyTypeDefaults();
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _applyTypeDefaults() {
    if (_type == TrackerType.scale) {
      _min.text = '1';
      _max.text = '5';
    } else {
      _min.clear();
      _max.clear();
    }
  }

  /// Пусто — null; не число — NaN (ошибка границ).
  static double? _parse(String raw) {
    final text = raw.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    return double.tryParse(text) ?? double.nan;
  }

  String _typeLabel(AppLocalizations l10n, TrackerType type) => switch (type) {
        TrackerType.number => l10n.trackerTypeNumber,
        TrackerType.scale => l10n.trackerTypeScale,
        TrackerType.duration => l10n.trackerTypeDuration,
        TrackerType.boolean => l10n.trackerTypeBoolean,
      };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final min = _parse(_min.text);
    final max = _parse(_max.text);
    final badNumber = (min != null && min.isNaN) || (max != null && max.isNaN);
    final draft = TrackerDraft(
      name: _name.text,
      type: _type,
      unit: _unit.text,
      minValue: badNumber ? null : min,
      maxValue: badNumber ? null : max,
    );
    final error = badNumber ? TrackerDraftError.rangeInvalid : draft.validate();
    if (error != null) {
      setState(() {
        _error = switch (error) {
          TrackerDraftError.nameEmpty => l10n.trackerNameRequired,
          TrackerDraftError.rangeInvalid => l10n.trackerRangeInvalid,
          TrackerDraftError.scaleRangeInvalid => l10n.trackerScaleInvalid,
        };
      });
      return;
    }

    setState(() => _busy = true);
    try {
      final repo = ref.read(analyticsRepositoryProvider);
      if (_editing) {
        await repo.updateTracker(widget.tracker!.id, draft);
      } else {
        await repo.createTracker(draft);
      }
      navigator.pop();
    } catch (_) {
      showMessageSnackBar(messenger, l10n.analyticsSaveFailed);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trackerDeleteTitle),
        content: Text(l10n.trackerDeleteBody),
        actions: [
          TextButton(
            key: const Key('tracker_delete_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('tracker_delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(analyticsRepositoryProvider)
          .deleteTracker(widget.tracker!.id);
      navigator.pop();
    } catch (_) {
      showMessageSnackBar(messenger, l10n.analyticsSaveFailed);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showUnit = _type == TrackerType.number;
    final showRange = _type == TrackerType.number || _type == TrackerType.scale;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        StSpacing.screen,
        0,
        StSpacing.screen,
        StSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editing ? l10n.trackerEditTitle : l10n.trackerNewTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: StSpacing.lg),
            TextField(
              key: const Key('tracker_name_field'),
              controller: _name,
              maxLength: kTrackerNameMax,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.trackerNameLabel),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: StSpacing.md),
            if (_editing)
              Text(
                l10n.trackerTypeFixed(_typeLabel(l10n, _type)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: StSpacing.sm,
                runSpacing: StSpacing.sm,
                children: [
                  for (final type in TrackerType.values)
                    ChoiceChip(
                      key: Key('tracker_type_${type.code}'),
                      label: Text(_typeLabel(l10n, type)),
                      selected: _type == type,
                      onSelected: (_) => setState(() {
                        _type = type;
                        _error = null;
                        _applyTypeDefaults();
                      }),
                    ),
                ],
              ),
            if (showUnit) ...[
              const SizedBox(height: StSpacing.md),
              TextField(
                key: const Key('tracker_unit_field'),
                controller: _unit,
                maxLength: kTrackerUnitMax,
                decoration: InputDecoration(labelText: l10n.trackerUnitLabel),
              ),
            ],
            if (showRange) ...[
              const SizedBox(height: StSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('tracker_min_field'),
                      controller: _min,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.trackerMinLabel),
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                  const SizedBox(width: StSpacing.lg),
                  Expanded(
                    child: TextField(
                      key: const Key('tracker_max_field'),
                      controller: _max,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.trackerMaxLabel),
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: StSpacing.sm),
              Text(
                _error!,
                key: const Key('tracker_editor_error'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: StSpacing.xl),
            Row(
              children: [
                if (_editing)
                  TextButton(
                    key: const Key('tracker_editor_delete'),
                    onPressed: _busy ? null : () => unawaited(_delete()),
                    child: Text(l10n.trackerDeleteAction),
                  ),
                const Spacer(),
                FilledButton(
                  key: const Key('tracker_editor_save'),
                  onPressed: _busy ? null : () => unawaited(_save()),
                  child: Text(l10n.actionSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
