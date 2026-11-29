import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/analytics/presentation/analytics_formatting.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Быстрый ввод значения за день. [prefill] — подсказка (например, из
/// дневника): значение подставляется, но сохраняет его пользователь.
Future<void> showTrackerEntrySheet(
  BuildContext context, {
  required Tracker tracker,
  required LocalDate date,
  TrackerEntry? existing,
  double? prefill,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TrackerEntrySheet(
      tracker: tracker,
      date: date,
      existing: existing,
      prefill: prefill,
    ),
  );
}

class TrackerEntrySheet extends ConsumerStatefulWidget {
  const TrackerEntrySheet({
    required this.tracker,
    required this.date,
    this.existing,
    this.prefill,
    super.key,
  });

  final Tracker tracker;
  final LocalDate date;
  final TrackerEntry? existing;
  final double? prefill;

  @override
  ConsumerState<TrackerEntrySheet> createState() => _TrackerEntrySheetState();
}

class _TrackerEntrySheetState extends ConsumerState<TrackerEntrySheet> {
  final _number = TextEditingController();
  final _hours = TextEditingController();
  final _minutes = TextEditingController();
  int? _scale;
  bool? _yes;
  String? _error;
  bool _busy = false;

  Tracker get _tracker => widget.tracker;

  @override
  void initState() {
    super.initState();
    final initial = widget.existing?.value ?? widget.prefill;
    if (initial == null) return;
    switch (_tracker.type) {
      case TrackerType.scale:
        _scale = initial.round();
      case TrackerType.boolean:
        _yes = initial >= 0.5;
      case TrackerType.duration:
        final total = initial.round();
        _hours.text = (total ~/ 60).toString();
        _minutes.text = (total % 60).toString();
      case TrackerType.number:
        _number.text = initial == initial.roundToDouble()
            ? initial.round().toString()
            : initial.toString();
    }
  }

  @override
  void dispose() {
    _number.dispose();
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  double? _readValue() {
    switch (_tracker.type) {
      case TrackerType.scale:
        return _scale?.toDouble();
      case TrackerType.boolean:
        final yes = _yes;
        return yes == null ? null : (yes ? 1.0 : 0.0);
      case TrackerType.number:
        final text = _number.text.trim().replaceAll(',', '.');
        return text.isEmpty ? null : double.tryParse(text);
      case TrackerType.duration:
        final hText = _hours.text.trim();
        final mText = _minutes.text.trim();
        if (hText.isEmpty && mText.isEmpty) return null;
        final h = hText.isEmpty ? 0 : int.tryParse(hText);
        final m = mText.isEmpty ? 0 : int.tryParse(mText);
        if (h == null || m == null || h < 0 || m < 0 || m > 59) return null;
        return (h * 60 + m).toDouble();
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final value = _readValue();
    if (value == null || !isValidEntryValue(_tracker, value)) {
      final hint = valueRangeHint(context, _tracker);
      setState(() {
        _error = hint == null
            ? l10n.analyticsValueInvalid
            : '${l10n.analyticsValueInvalid} $hint';
      });
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(analyticsRepositoryProvider)
          .setEntry(_tracker.id, widget.date, value);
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
    setState(() => _busy = true);
    try {
      await ref
          .read(analyticsRepositoryProvider)
          .deleteEntry(_tracker.id, widget.date);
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
    final today = ref.watch(todayProvider);
    final unit = trackerUnit(l10n, _tracker);

    Widget input;
    switch (_tracker.type) {
      case TrackerType.scale:
        final min = (_tracker.minValue ?? 1).round();
        final max = (_tracker.maxValue ?? 5).round();
        input = Wrap(
          spacing: StSpacing.sm,
          runSpacing: StSpacing.sm,
          children: [
            for (var v = min; v <= max; v++)
              ChoiceChip(
                key: Key('entry_scale_$v'),
                label: Text('$v'),
                selected: _scale == v,
                onSelected: (_) => setState(() {
                  _scale = v;
                  _error = null;
                }),
              ),
          ],
        );
      case TrackerType.boolean:
        input = Wrap(
          spacing: StSpacing.sm,
          children: [
            ChoiceChip(
              key: const Key('entry_yes'),
              label: Text(l10n.answerYes),
              selected: _yes == true,
              onSelected: (_) => setState(() {
                _yes = true;
                _error = null;
              }),
            ),
            ChoiceChip(
              key: const Key('entry_no'),
              label: Text(l10n.answerNo),
              selected: _yes == false,
              onSelected: (_) => setState(() {
                _yes = false;
                _error = null;
              }),
            ),
          ],
        );
      case TrackerType.duration:
        input = Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('entry_hours_field'),
                controller: _hours,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.unitHoursShort),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            const SizedBox(width: StSpacing.lg),
            Expanded(
              child: TextField(
                key: const Key('entry_minutes_field'),
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.unitMinutesShort),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
          ],
        );
      case TrackerType.number:
        input = TextField(
          key: const Key('entry_number_field'),
          controller: _number,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(suffixText: unit),
          onChanged: (_) => setState(() => _error = null),
        );
    }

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
            Text(trackerName(l10n, _tracker), style: theme.textTheme.titleLarge),
            const SizedBox(height: StSpacing.xs),
            Text(
              formatDueDate(context, widget.date, today),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: StSpacing.lg),
            input,
            if (_error != null) ...[
              const SizedBox(height: StSpacing.sm),
              Text(
                _error!,
                key: const Key('entry_error'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: StSpacing.xl),
            Row(
              children: [
                if (widget.existing != null)
                  TextButton(
                    key: const Key('tracker_entry_delete'),
                    onPressed: _busy ? null : () => unawaited(_delete()),
                    child: Text(l10n.analyticsDeleteEntry),
                  ),
                const Spacer(),
                FilledButton(
                  key: const Key('tracker_entry_save'),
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
