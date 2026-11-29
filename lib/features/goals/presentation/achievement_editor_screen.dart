import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goals_repository.dart';
import 'package:studytrack/features/goals/presentation/goals_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Редактор достижения. Явное «Сохранить» и вопрос при выходе с изменениями.
class AchievementEditorScreen extends ConsumerStatefulWidget {
  const AchievementEditorScreen({this.achievementId, super.key});

  /// null — новое достижение.
  final String? achievementId;

  @override
  ConsumerState<AchievementEditorScreen> createState() =>
      _AchievementEditorScreenState();
}

class _AchievementEditorScreenState
    extends ConsumerState<AchievementEditorScreen> {
  late final AchievementsRepository _repository;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _noteController = TextEditingController();

  String? _id;
  String? _goalId;
  late LocalDate _date;
  bool _loaded = false;
  bool _notFound = false;
  bool _saving = false;
  AchievementDraft? _initial;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(achievementsRepositoryProvider);
    _id = widget.achievementId;
    _date = ref.read(todayProvider);
    if (_id == null) {
      _loaded = true;
      _initial = _draft();
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    Achievement? item;
    try {
      item = await _repository.getAchievement(_id!);
    } catch (_) {
      item = null;
    }
    if (!mounted) return;
    if (item == null) {
      setState(() => _notFound = true);
      return;
    }
    final loaded = item;
    setState(() {
      _titleController.text = loaded.title;
      _descriptionController.text = loaded.description;
      _noteController.text = loaded.note;
      _date = loaded.achievedOn;
      _goalId = loaded.goalId;
      _loaded = true;
      _initial = _draft();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  AchievementDraft _draft() {
    return AchievementDraft(
      id: _id,
      title: _titleController.text,
      description: _descriptionController.text,
      achievedOn: _date,
      note: _noteController.text,
      goalId: _goalId,
    );
  }

  bool get _dirty => _loaded && _initial != null && _draft() != _initial;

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

  Future<void> _save() async {
    if (_saving) return;
    final draft = _draft();
    if (!draft.isValid) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    setState(() => _saving = true);
    try {
      await _repository.save(draft);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    if (!mounted) return;
    setState(() {
      _initial = draft;
      _saving = false;
    });
    router.pop();
  }

  Future<void> _delete() async {
    final id = _id;
    if (id == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final repository = _repository;
    try {
      await repository.softDelete(id);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    showUndoSnackBar(
      messenger,
      message: l10n.achievementDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () => unawaited(repository.restore(id)),
    );
    if (mounted) {
      setState(() => _initial = _draft());
      router.pop();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _date = LocalDate.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (_notFound) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.emoji_events_outlined,
          title: l10n.achievementNotFound,
          message: l10n.achievementNotFoundMessage,
        ),
      );
    }
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final today = ref.watch(todayProvider);
    final isNew = _id == null;
    final canSave = _draft().isValid && !_saving;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        if (await _confirmDiscard() && mounted) {
          setState(() => _initial = _draft());
          router.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNew ? l10n.achievementEditorNew : l10n.achievementEditorEdit,
          ),
          actions: [
            if (!isNew)
              IconButton(
                key: const Key('achievement_delete_button'),
                tooltip: l10n.achievementDeleteTooltip,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => unawaited(_delete()),
              ),
            TextButton(
              key: const Key('achievement_save_button'),
              onPressed: canSave ? () => unawaited(_save()) : null,
              child: Text(l10n.actionSave),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.screen,
            0,
            StSpacing.screen,
            StSpacing.xxl,
          ),
          children: [
            TextField(
              key: const Key('achievement_title_field'),
              controller: _titleController,
              autofocus: isNew,
              maxLength: kAchievementTitleMax,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                hintText: l10n.achievementTitleHint,
                border: InputBorder.none,
                counterText: '',
              ),
            ),
            TextField(
              key: const Key('achievement_description_field'),
              controller: _descriptionController,
              onChanged: (_) => setState(() {}),
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.achievementDescriptionHint,
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: StSpacing.lg),
            Text(l10n.achievementDateLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: StSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                key: const Key('achievement_date_row'),
                avatar: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(formatDueDate(context, _date, today)),
                onPressed: () => unawaited(_pickDate()),
              ),
            ),
            const SizedBox(height: StSpacing.lg),
            TextField(
              key: const Key('achievement_note_field'),
              controller: _noteController,
              onChanged: (_) => setState(() {}),
              minLines: 2,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.achievementNoteHint),
            ),
          ],
        ),
      ),
    );
  }
}
