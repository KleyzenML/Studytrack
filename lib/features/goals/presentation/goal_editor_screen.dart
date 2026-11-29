import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';
import 'package:studytrack/features/goals/domain/goals_repository.dart';
import 'package:studytrack/features/goals/presentation/goal_formatting.dart';
import 'package:studytrack/features/goals/presentation/goals_providers.dart';
import 'package:studytrack/features/goals/presentation/link_tasks_sheet.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Одна строка этапа в редакторе: у каждой свой контроллер текста.
class _MilestoneField {
  _MilestoneField({this.id, String title = '', this.isDone = false})
      : controller = TextEditingController(text: title);

  final String? id;
  final TextEditingController controller;
  bool isDone;

  MilestoneDraft toDraft() =>
      MilestoneDraft(id: id, title: controller.text, isDone: isDone);
}

/// Редактор цели: поля, этапы, прогресс, связанные задачи. Явное
/// «Сохранить» и вопрос при выходе с несохранёнными изменениями.
class GoalEditorScreen extends ConsumerStatefulWidget {
  const GoalEditorScreen({this.goalId, super.key});

  /// null — новая цель.
  final String? goalId;

  @override
  ConsumerState<GoalEditorScreen> createState() => _GoalEditorScreenState();
}

class _GoalEditorScreenState extends ConsumerState<GoalEditorScreen> {
  late final GoalsRepository _repository;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _newMilestoneController = TextEditingController();
  final _milestones = <_MilestoneField>[];

  GoalHorizon _horizon = GoalHorizon.short;
  GoalStatus _status = GoalStatus.active;
  LocalDate? _deadline;
  int? _manualProgress;
  List<LinkedTask> _linked = [];

  String? _id;
  bool _loaded = false;
  bool _notFound = false;
  bool _saving = false;
  GoalDraft? _initial;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(goalsRepositoryProvider);
    _id = widget.goalId;
    if (_id == null) {
      _loaded = true;
      _initial = _draft();
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    Goal? goal;
    try {
      goal = await _repository.getGoal(_id!);
    } catch (_) {
      goal = null;
    }
    if (!mounted) return;
    if (goal == null) {
      setState(() => _notFound = true);
      return;
    }
    final loaded = goal;
    setState(() {
      _titleController.text = loaded.title;
      _descriptionController.text = loaded.description;
      _horizon = loaded.horizon;
      _status = loaded.status;
      _deadline = loaded.deadline;
      _manualProgress = loaded.manualProgress;
      _linked = loaded.linkedTasks;
      for (final m in loaded.milestones) {
        _milestones.add(
          _MilestoneField(id: m.id, title: m.title, isDone: m.isDone),
        );
      }
      _loaded = true;
      _initial = _draft();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _newMilestoneController.dispose();
    for (final field in _milestones) {
      field.controller.dispose();
    }
    super.dispose();
  }

  GoalDraft _draft() {
    return GoalDraft(
      id: _id,
      title: _titleController.text,
      description: _descriptionController.text,
      horizon: _horizon,
      deadline: _deadline,
      status: _status,
      manualProgress: _manualProgress,
      milestones: [for (final m in _milestones) m.toDraft()],
      linkedTaskIds: [for (final t in _linked) t.id],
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
    _commitNewMilestone();
    final draft = _draft();
    if (!draft.isValid) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final achievements = ref.read(achievementsRepositoryProvider);
    final today = ref.read(todayProvider);
    final wasAchieved = _initial?.status == GoalStatus.achieved;

    setState(() => _saving = true);
    final String id;
    try {
      id = await _repository.save(draft);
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

    // Цель только что стала достигнутой — предлагаем создать достижение.
    if (draft.status == GoalStatus.achieved && !wasAchieved) {
      showUndoSnackBar(
        messenger,
        message: l10n.goalAchievedOffer,
        actionLabel: l10n.goalAddAchievement,
        onUndo: () => unawaited(
          _addAchievement(achievements, draft, id, today, messenger, l10n),
        ),
      );
    }
  }

  static Future<void> _addAchievement(
    AchievementsRepository achievements,
    GoalDraft draft,
    String goalId,
    LocalDate today,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    try {
      await achievements.save(
        AchievementDraft(
          title: draft.title.trim(),
          description: draft.description.trim(),
          achievedOn: today,
          goalId: goalId,
        ),
      );
      showMessageSnackBar(messenger, l10n.achievementAdded);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
    }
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
      message: l10n.goalDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () => unawaited(repository.restore(id)),
    );
    if (mounted) {
      setState(() => _initial = _draft()); // без вопроса о несохранённом
      router.pop();
    }
  }

  Future<void> _pickDeadline() async {
    final today = ref.read(todayProvider);
    final initial = _deadline ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _deadline = LocalDate.fromDateTime(picked));
  }

  void _commitNewMilestone() {
    final text = _newMilestoneController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _milestones.add(_MilestoneField(title: text));
      _newMilestoneController.clear();
    });
  }

  void _removeMilestone(_MilestoneField field) {
    setState(() => _milestones.remove(field));
    // Контроллер освобождаем после перерисовки: пока строка ещё в дереве,
    // TextField им пользуется.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      field.controller.dispose();
    });
  }

  Future<void> _linkTasks() async {
    // Список задач подгружается заранее (экран следит за провайдером).
    // Если он ещё не пришёл, ждём недолго, но лист открываем в любом случае.
    var linkable = ref.read(linkableTasksProvider).value ?? const <LinkedTask>[];
    if (!ref.read(linkableTasksProvider).hasValue) {
      try {
        linkable = await ref
            .read(linkableTasksProvider.future)
            .timeout(const Duration(seconds: 2));
      } catch (_) {
        linkable = const [];
      }
      if (!mounted) return;
    }
    final available = <String, LinkedTask>{
      for (final t in _linked) t.id: t,
      for (final t in linkable) t.id: t,
    };
    final chosen = await showLinkTasksSheet(
      context,
      available: available.values.toList(),
      selected: {for (final t in _linked) t.id},
    );
    if (chosen == null) return;
    setState(() {
      _linked = [
        for (final entry in available.entries)
          if (chosen.contains(entry.key)) entry.value,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_notFound) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.flag_outlined,
          title: l10n.goalNotFound,
          message: l10n.goalNotFoundMessage,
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
    // Следим за списком задач, чтобы он был загружен к нажатию кнопки.
    ref.watch(linkableTasksProvider);
    final isNew = _id == null;
    final draft = _draft();
    final hasMilestones = draft.cleanMilestones.isNotEmpty;
    final progress = draftProgress(draft);
    final canSave = draft.isValid && !_saving;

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
          title: Text(isNew ? l10n.goalEditorNew : l10n.goalEditorEdit),
          actions: [
            if (!isNew)
              IconButton(
                key: const Key('goal_delete_button'),
                tooltip: l10n.goalDeleteTooltip,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => unawaited(_delete()),
              ),
            TextButton(
              key: const Key('goal_save_button'),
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
              key: const Key('goal_title_field'),
              controller: _titleController,
              autofocus: isNew,
              maxLength: kGoalTitleMax,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                hintText: l10n.goalTitleHint,
                border: InputBorder.none,
                counterText: '',
              ),
            ),
            TextField(
              key: const Key('goal_description_field'),
              controller: _descriptionController,
              onChanged: (_) => setState(() {}),
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.goalDescriptionHint,
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: StSpacing.lg),
            Text(l10n.goalHorizonLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: StSpacing.sm),
            Wrap(
              spacing: StSpacing.sm,
              children: [
                for (final horizon in GoalHorizon.values)
                  ChoiceChip(
                    key: Key('goal_horizon_${horizon.code}'),
                    label: Text(horizonLabel(l10n, horizon)),
                    selected: _horizon == horizon,
                    onSelected: (_) => setState(() => _horizon = horizon),
                  ),
              ],
            ),
            const SizedBox(height: StSpacing.lg),
            Text(l10n.goalDeadlineLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: StSpacing.sm),
            Row(
              children: [
                ActionChip(
                  key: const Key('goal_deadline_row'),
                  avatar: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                    _deadline == null
                        ? l10n.goalNoDeadline
                        : formatDueDate(context, _deadline!, today),
                  ),
                  onPressed: () => unawaited(_pickDeadline()),
                ),
                if (_deadline != null)
                  IconButton(
                    key: const Key('goal_deadline_clear'),
                    tooltip: l10n.goalClearDeadline,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _deadline = null),
                  ),
              ],
            ),
            if (!isNew) ...[
              const SizedBox(height: StSpacing.lg),
              Text(l10n.goalStatusLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: StSpacing.sm),
              Wrap(
                spacing: StSpacing.sm,
                children: [
                  for (final status in GoalStatus.values)
                    ChoiceChip(
                      key: Key('goal_status_${status.code}'),
                      label: Text(statusLabel(l10n, status)),
                      selected: _status == status,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                ],
              ),
            ],
            const SizedBox(height: StSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.goalProgressLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  '$progress%',
                  key: const Key('goal_progress_value'),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: StSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress / 100,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: StSpacing.sm),
            if (hasMilestones)
              Text(
                l10n.goalProgressBySteps,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else ...[
              Text(
                l10n.goalProgressManualHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Slider(
                key: const Key('goal_manual_slider'),
                value: (_manualProgress ?? 0).toDouble(),
                max: 100,
                divisions: 20,
                label: '${_manualProgress ?? 0}%',
                onChanged: (v) => setState(() => _manualProgress = v.round()),
              ),
            ],
            const SizedBox(height: StSpacing.xl),
            Text(l10n.goalMilestonesTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: StSpacing.sm),
            for (var i = 0; i < _milestones.length; i++)
              Row(
                key: ObjectKey(_milestones[i]),
                children: [
                  Checkbox(
                    key: Key('goal_milestone_check_$i'),
                    value: _milestones[i].isDone,
                    onChanged: (on) =>
                        setState(() => _milestones[i].isDone = on ?? false),
                  ),
                  Expanded(
                    child: TextField(
                      key: Key('goal_milestone_field_$i'),
                      controller: _milestones[i].controller,
                      maxLength: kMilestoneTitleMax,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    key: Key('goal_milestone_delete_$i'),
                    tooltip: l10n.goalMilestoneDelete,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => _removeMilestone(_milestones[i]),
                  ),
                ],
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('goal_milestone_input'),
                    controller: _newMilestoneController,
                    maxLength: kMilestoneTitleMax,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _commitNewMilestone(),
                    decoration: InputDecoration(
                      hintText: l10n.goalMilestoneAddHint,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: StSpacing.sm),
                IconButton.filledTonal(
                  key: const Key('goal_milestone_add'),
                  tooltip: l10n.goalMilestoneAdd,
                  icon: const Icon(Icons.add_rounded),
                  onPressed: _commitNewMilestone,
                ),
              ],
            ),
            const SizedBox(height: StSpacing.xl),
            Text(
              l10n.goalLinkedTasksTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: StSpacing.xs),
            Text(
              l10n.goalLinkedTasksNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            for (final task in _linked)
              ListTile(
                key: Key('goal_linked_${task.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  task.isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: task.isDone ? scheme.primary : null,
                ),
                title: Text(task.title),
                onTap: () => unawaited(context.push(AppRoutes.taskEdit(task.id))),
                trailing: IconButton(
                  tooltip: l10n.goalUnlinkTask,
                  icon: const Icon(Icons.link_off_rounded),
                  onPressed: () => setState(() {
                    _linked = [
                      for (final t in _linked)
                        if (t.id != task.id) t,
                    ];
                  }),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('goal_link_tasks'),
                onPressed: () => unawaited(_linkTasks()),
                icon: const Icon(Icons.link_rounded),
                label: Text(l10n.goalLinkTasks),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
