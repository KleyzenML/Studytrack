import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/domain/letter_presets.dart';
import 'package:studytrack/features/journal/presentation/letters_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Написать письмо и запечатать до выбранного времени.
class LetterComposeScreen extends ConsumerStatefulWidget {
  const LetterComposeScreen({super.key});

  @override
  ConsumerState<LetterComposeScreen> createState() =>
      _LetterComposeScreenState();
}

class _LetterComposeScreenState extends ConsumerState<LetterComposeScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  late WallTime _openAt;
  bool _saving = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // По умолчанию — через месяц, в 09:00.
    final today = ref.read(todayProvider);
    _openAt = WallTime(presetDate(today, LetterPreset.month), 9 * 60);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  bool get _hasText => _bodyController.text.trim().isNotEmpty;

  bool _isFuture(DateTime now) => _openAt.toDateTime().isAfter(now);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _openAt.date.toDateTime(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _openAt = _openAt.withDate(LocalDate.fromDateTime(picked)));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _openAt.hour, minute: _openAt.minute),
    );
    if (picked == null) return;
    setState(
      () => _openAt = WallTime(_openAt.date, picked.hour * 60 + picked.minute),
    );
  }

  Future<bool> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.taskDiscardTitle),
        content: Text(l10n.taskDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.taskKeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.taskDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _seal() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final repository = ref.read(lettersRepositoryProvider);
    final today = ref.read(todayProvider);
    final when = formatWall(context, _openAt, today);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.letterSealTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.letterSealBody(when)),
            const SizedBox(height: StSpacing.md),
            Text(
              l10n.letterSealDisclaimer,
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('letter_seal_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.letterSeal),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    try {
      await repository.create(
        LetterDraft(
          title: _titleController.text,
          body: _bodyController.text,
          openAt: _openAt,
        ),
      );
    } on LetterOpenTimeException {
      if (mounted) setState(() => _saving = false);
      showMessageSnackBar(messenger, l10n.letterTimeInPast);
      return;
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    if (!mounted) return;
    setState(() => _done = true);
    router.pop();
    showMessageSnackBar(messenger, l10n.letterSealed(when));
  }

  Widget _preset(String label, LetterPreset preset, String keyName) {
    final today = ref.read(todayProvider);
    final target = presetDate(today, preset);
    return ActionChip(
      key: Key('letter_preset_$keyName'),
      label: Text(label),
      onPressed: () => setState(() => _openAt = _openAt.withDate(target)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final now = ref.watch(letterClockProvider)();
    final future = _isFuture(now);
    final canSeal = _hasText && future && !_saving;

    return PopScope(
      canPop: _done || !_hasText,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        if (await _confirmDiscard() && mounted) {
          setState(() => _done = true);
          router.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.letterComposeTitle)),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('letter_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                style: theme.textTheme.headlineSmall,
                decoration: InputDecoration(
                  hintText: l10n.journalTitleHint,
                  border: InputBorder.none,
                ),
              ),
              Expanded(
                child: TextField(
                  key: const Key('letter_body_field'),
                  controller: _bodyController,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: l10n.letterBodyHint,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const Divider(),
              Text(l10n.letterOpenLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: StSpacing.sm),
              Wrap(
                spacing: StSpacing.sm,
                children: [
                  ActionChip(
                    key: const Key('letter_date_row'),
                    avatar: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(formatDueDate(context, _openAt.date, today)),
                    onPressed: () => unawaited(_pickDate()),
                  ),
                  ActionChip(
                    key: const Key('letter_time_row'),
                    avatar: const Icon(Icons.schedule_rounded, size: 18),
                    label: Text(formatMinutes(context, _openAt.minutes)),
                    onPressed: () => unawaited(_pickTime()),
                  ),
                ],
              ),
              const SizedBox(height: StSpacing.sm),
              Wrap(
                spacing: StSpacing.sm,
                children: [
                  _preset(l10n.letterPresetWeek, LetterPreset.week, 'week'),
                  _preset(l10n.letterPresetMonth, LetterPreset.month, 'month'),
                  _preset(
                    l10n.letterPresetThreeMonths,
                    LetterPreset.threeMonths,
                    'three_months',
                  ),
                  _preset(l10n.letterPresetYear, LetterPreset.year, 'year'),
                ],
              ),
              if (!future)
                Padding(
                  padding: const EdgeInsets.only(top: StSpacing.sm),
                  child: Text(
                    l10n.letterTimeInPast,
                    key: const Key('letter_time_error'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: StSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('letter_seal_button'),
                  onPressed: canSeal ? () => unawaited(_seal()) : null,
                  icon: const Icon(Icons.lock_outline_rounded),
                  label: Text(l10n.letterSeal),
                ),
              ),
              SizedBox(
                height: StSpacing.lg + MediaQuery.paddingOf(context).bottom,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
