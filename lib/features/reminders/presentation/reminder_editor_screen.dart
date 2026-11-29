import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/notifications/permission_helper.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminders_repository.dart';
import 'package:studytrack/features/reminders/presentation/reminders_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/models/recurrence.dart';
import 'package:studytrack/shared/widgets/recurrence_sheet.dart';

/// Ближайший ровный час: значение по умолчанию для нового напоминания.
WallTime defaultReminderTime(DateTime now) {
  final next = DateTime(now.year, now.month, now.day, now.hour + 1);
  return WallTime.fromDateTime(next);
}

/// Редактор самостоятельного напоминания. Привязанные к задачам
/// напоминания правятся в редакторе задачи.
class ReminderEditorScreen extends ConsumerStatefulWidget {
  const ReminderEditorScreen({this.reminderId, super.key});

  /// null — создаём новое.
  final String? reminderId;

  @override
  ConsumerState<ReminderEditorScreen> createState() =>
      _ReminderEditorScreenState();
}

class _ReminderEditorScreenState extends ConsumerState<ReminderEditorScreen> {
  late final RemindersRepository _repository;
  final _titleController = TextEditingController();

  late WallTime _remindAt = defaultReminderTime(DateTime.now());
  Recurrence? _repeat;
  bool _enabled = true;

  bool _loaded = false;
  bool _notFound = false;
  bool _saving = false;

  late ReminderDraft _initial = _draft();

  @override
  void initState() {
    super.initState();
    _repository = ref.read(remindersRepositoryProvider);
    _titleController.addListener(_onChanged);
    if (widget.reminderId == null) {
      _loaded = true;
    } else {
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    Reminder? reminder;
    try {
      reminder = await _repository.getReminder(widget.reminderId!);
    } catch (_) {
      reminder = null;
    }
    if (!mounted) return;

    // Привязанные к задачам правятся в задаче, здесь их нет.
    if (reminder == null || reminder.isLinked) {
      setState(() {
        _notFound = true;
        _loaded = true;
      });
      return;
    }

    final loaded = reminder;
    setState(() {
      _titleController.text = loaded.title;
      _remindAt = loaded.remindAt;
      _repeat = loaded.repeat;
      _enabled = loaded.isEnabled;
      _loaded = true;
      _initial = _draft();
    });
  }

  ReminderDraft _draft() => ReminderDraft(
        id: widget.reminderId,
        title: _titleController.text,
        remindAt: _remindAt,
        repeat: _repeat,
        isEnabled: _enabled,
      );

  bool get _dirty => _draft() != _initial;

  String _problemText(AppLocalizations l10n, ReminderDraftProblem problem) {
    return switch (problem) {
      ReminderDraftProblem.noTitle => l10n.reminderProblemNoTitle,
      ReminderDraftProblem.repeatWithoutDays => l10n.taskProblemRepeatWithoutDays,
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final draft = _draft();
    final problem = draft.problem;
    if (problem != null) {
      showMessageSnackBar(messenger, _problemText(l10n, problem));
      return;
    }

    setState(() => _saving = true);
    try {
      await _repository.save(draft);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showMessageSnackBar(messenger, l10n.reminderSaveError);
      }
      return;
    }
    await askNotificationPermissionIfNeeded(ref);
    if (!mounted) return;
    setState(() => _initial = draft);
    router.pop();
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

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.reminderDeleteTitle),
        content: Text(l10n.reminderDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _repository.delete(widget.reminderId!);
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    if (!mounted) return;
    setState(() => _initial = _draft());
    router.pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _remindAt.date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _remindAt = _remindAt.withDate(LocalDate.fromDateTime(picked)));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _remindAt.hour, minute: _remindAt.minute),
    );
    if (picked == null) return;
    setState(() {
      _remindAt = WallTime(_remindAt.date, picked.hour * 60 + picked.minute);
    });
  }

  Future<void> _pickRepeat() async {
    final choice = await showRecurrenceSheet(context, current: _repeat);
    if (choice == null) return;
    setState(() => _repeat = choice.rule);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_notFound) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.search_off_rounded,
          title: l10n.reminderNotFound,
          message: l10n.reminderNotFoundMessage,
        ),
      );
    }

    final isNew = widget.reminderId == null;
    final today = LocalDate.fromDateTime(DateTime.now());
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        final discard = await _confirmDiscard();
        if (discard && mounted) {
          setState(() => _initial = _draft());
          router.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNew ? l10n.reminderEditorNewTitle : l10n.reminderEditorEditTitle,
          ),
          actions: [
            if (!isNew)
              IconButton(
                tooltip: l10n.reminderDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => unawaited(_delete()),
              ),
            TextButton(
              key: const Key('reminder_save_button'),
              onPressed: _saving ? null : () => unawaited(_save()),
              child: Text(l10n.actionSave),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.screen,
            StSpacing.sm,
            StSpacing.screen,
            StSpacing.xxl,
          ),
          children: [
            TextField(
              key: const Key('reminder_title_field'),
              controller: _titleController,
              autofocus: isNew,
              textCapitalization: TextCapitalization.sentences,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                hintText: l10n.reminderTitleHint,
                border: InputBorder.none,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              key: const Key('reminder_date_row'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event_rounded, color: scheme.onSurfaceVariant),
              title: Text(l10n.taskDueDateLabel),
              subtitle: Text(formatDueDate(context, _remindAt.date, today)),
              onTap: () => unawaited(_pickDate()),
            ),
            ListTile(
              key: const Key('reminder_time_row'),
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.schedule_rounded, color: scheme.onSurfaceVariant),
              title: Text(l10n.taskTimeLabel),
              subtitle: Text(formatMinutes(context, _remindAt.minutes)),
              onTap: () => unawaited(_pickTime()),
            ),
            ListTile(
              key: const Key('reminder_repeat_row'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.repeat_rounded, color: scheme.onSurfaceVariant),
              title: Text(l10n.taskRepeatLabel),
              subtitle: Text(
                _repeat == null
                    ? l10n.repeatNone
                    : recurrenceLabel(l10n, _repeat!),
              ),
              onTap: () => unawaited(_pickRepeat()),
            ),
            SwitchListTile(
              key: const Key('reminder_enabled_switch'),
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.notifications_active_outlined,
                color: scheme.onSurfaceVariant,
              ),
              title: Text(l10n.reminderEnabledLabel),
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
            ),
          ],
        ),
      ),
    );
  }
}
