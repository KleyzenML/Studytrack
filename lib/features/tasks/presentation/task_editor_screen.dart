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
import 'package:studytrack/features/tasks/domain/recurrence.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/tasks_repository.dart';
import 'package:studytrack/features/tasks/presentation/recurrence_sheet.dart';
import 'package:studytrack/features/tasks/presentation/task_category_actions.dart';
import 'package:studytrack/features/tasks/presentation/task_formatting.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';
import 'package:studytrack/shared/models/category_item.dart';
import 'package:studytrack/shared/widgets/category_picker_sheet.dart';

/// Строка подзадачи в редакторе: своё поле ввода и отметка.
class _SubtaskRow {
  _SubtaskRow({this.id, String title = '', this.isDone = false})
      : controller = TextEditingController(text: title);

  final String? id;
  final TextEditingController controller;
  bool isDone;

  void dispose() => controller.dispose();
}

/// Редактор задачи. Есть явная кнопка «Сохранить»: у задачи обязательное
/// название и несколько связанных полей, поэтому автосохранение
/// (как в заметках) тут не подходит. При выходе с несохранёнными
/// изменениями спрашиваем подтверждение.
class TaskEditorScreen extends ConsumerStatefulWidget {
  const TaskEditorScreen({this.taskId, this.initialDate, super.key});

  /// null — создаём новую задачу.
  final String? taskId;

  /// Для новой задачи: день, выбранный в планировщике.
  final LocalDate? initialDate;

  @override
  ConsumerState<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends ConsumerState<TaskEditorScreen> {
  late final TasksRepository _repository;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subtasks = <_SubtaskRow>[];

  LocalDate? _dueDate;
  int? _dueMinutes;
  int? _plannedDurationMin;
  TaskPriority _priority = TaskPriority.medium;
  String? _categoryId;
  Recurrence? _recurrence;
  WallTime? _remindAt;

  /// Статус задачи (меняется из меню, не из формы).
  TaskStatus _status = TaskStatus.todo;

  bool _loaded = false;
  bool _notFound = false;
  bool _saving = false;

  /// Что было на момент открытия. По сравнению с этим понимаем, есть ли
  /// несохранённые изменения.
  TaskDraft _initial = const TaskDraft();

  @override
  void initState() {
    super.initState();
    _repository = ref.read(tasksRepositoryProvider);
    _dueDate = widget.initialDate;
    _titleController.addListener(_onChanged);
    _descriptionController.addListener(_onChanged);
    if (widget.taskId == null) {
      _loaded = true;
      // День из планировщика — не «несохранённая правка».
      _initial = _draft();
    } else {
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final row in _subtasks) {
      row.dispose();
    }
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    Task? task;
    try {
      task = await _repository.getTask(widget.taskId!);
    } catch (_) {
      task = null;
    }
    if (!mounted) return;

    if (task == null) {
      setState(() {
        _notFound = true;
        _loaded = true;
      });
      return;
    }

    final loaded = task;
    setState(() {
      _titleController.text = loaded.title;
      _descriptionController.text = loaded.description;
      _dueDate = loaded.dueDate;
      _dueMinutes = loaded.dueMinutes;
      _plannedDurationMin = loaded.plannedDurationMin;
      _priority = loaded.priority;
      _categoryId = loaded.categoryId;
      _recurrence = loaded.recurrence;
      _remindAt = loaded.remindAt;
      _status = loaded.status;
      for (final sub in loaded.subtasks) {
        _subtasks.add(
          _SubtaskRow(id: sub.id, title: sub.title, isDone: sub.isDone),
        );
      }
      _loaded = true;
      _initial = _draft();
    });
  }

  TaskDraft _draft() {
    return TaskDraft(
      id: widget.taskId,
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _dueDate,
      dueMinutes: _dueMinutes,
      plannedDurationMin: _plannedDurationMin,
      priority: _priority,
      categoryId: _categoryId,
      recurrence: _recurrence,
      remindAt: _remindAt,
      subtasks: [
        for (final row in _subtasks)
          SubtaskDraft(
            id: row.id,
            title: row.controller.text,
            isDone: row.isDone,
          ),
      ],
    );
  }

  bool get _dirty => _draft() != _initial;

  // ---------------------------------------------------------------- действия

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final draft = _draft();
    final problem = draft.problem;
    if (problem != null) {
      showMessageSnackBar(messenger, problemText(l10n, problem));
      return;
    }

    setState(() => _saving = true);
    try {
      await _repository.save(draft);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showMessageSnackBar(messenger, l10n.taskSaveError);
      }
      return;
    }
    if (draft.remindAt != null) await askNotificationPermissionIfNeeded(ref);
    if (!mounted) return;
    // Сохранено: выходим без вопроса о несохранённом.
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

  Future<void> _changeStatus(TaskStatus status) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await _repository.setStatus(widget.taskId!, status);
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    if (!mounted) return;
    // Статус уже записан отдельно, а правки формы сохраняются кнопкой —
    // поэтому закрываем экран только если форму не трогали.
    if (!_dirty) {
      router.pop();
    } else {
      setState(() => _status = status);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final id = widget.taskId!;

    try {
      await _repository.softDelete(id);
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    // Закрываем без вопроса о несохранённом: задача удалена.
    setState(() => _initial = _draft());
    router.pop();
    showUndoSnackBar(
      messenger,
      message: l10n.taskDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () => unawaited(_repository.restore(id)),
    );
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: (_dueDate ?? today).toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    _setDate(LocalDate.fromDateTime(picked));
  }

  void _setDate(LocalDate? date) {
    setState(() {
      _dueDate = date;
      if (date == null) {
        _dueMinutes = null;
        _recurrence = null; // повтор без даты невозможен
      } else if (_recurrence?.dayOfMonth != null) {
        // Число месяца пересчитается от новой даты.
        _recurrence = _recurrence!.withDayOfMonth(null);
      }
    });
  }

  Future<void> _pickTime() async {
    final current = _dueMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      _dueMinutes = picked.hour * 60 + picked.minute;
      // Время без даты не имеет смысла: ставим сегодня.
      _dueDate ??= ref.read(todayProvider);
    });
  }

  Future<void> _pickRecurrence() async {
    final choice = await showRecurrenceSheet(context, current: _recurrence);
    if (choice == null) return;
    setState(() {
      final rule = choice.rule;
      _recurrence = rule?.withSpawned(_recurrence?.spawnedId);
      if (rule != null) _dueDate ??= ref.read(todayProvider);
    });
  }

  /// Напоминание относительно срока. Если у задачи нет времени,
  /// считаем от 09:00 — разумное время для напоминания на день.
  void _remindBefore(Duration before) {
    final due = _dueDate;
    if (due == null) return;
    final base = WallTime(due, _dueMinutes ?? 9 * 60).toDateTime();
    setState(() => _remindAt = WallTime.fromDateTime(base.subtract(before)));
  }

  Future<void> _pickReminder() async {
    final today = ref.read(todayProvider);
    final current = _remindAt ??
        WallTime(_dueDate ?? today, _dueMinutes ?? 9 * 60);
    final date = await showDatePicker(
      context: context,
      initialDate: current.date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (time == null) return;
    setState(() {
      _remindAt = WallTime(
        LocalDate.fromDateTime(date),
        time.hour * 60 + time.minute,
      );
    });
  }

  Future<void> _pickCategory() async {
    final choice = await showCategoryPicker(
      context,
      actions: taskCategoryActions(ref),
      selectable: true,
      selectedId: _categoryId,
    );
    if (choice == null) return;
    setState(() => _categoryId = choice.id);
  }

  void _addSubtask() {
    setState(() => _subtasks.add(_SubtaskRow()));
  }

  void _removeSubtask(_SubtaskRow row) {
    setState(() => _subtasks.remove(row));
    // Контроллер освобождаем после перестроения, пока поле ещё в дереве.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  // ---------------------------------------------------------------- экран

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
          title: l10n.taskNotFound,
          message: l10n.taskNotFoundMessage,
        ),
      );
    }

    final isNew = widget.taskId == null;
    final categories =
        ref.watch(taskCategoriesProvider).value ?? const <CategoryItem>[];
    CategoryItem? category;
    for (final c in categories) {
      if (c.id == _categoryId) category = c;
    }
    final today = ref.watch(todayProvider);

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
          title: Text(isNew ? l10n.taskEditorNewTitle : l10n.taskEditorEditTitle),
          actions: [
            if (!isNew)
              PopupMenuButton<String>(
                tooltip: l10n.taskMoreActions,
                onSelected: (value) {
                  switch (value) {
                    case 'cancel':
                      unawaited(_changeStatus(TaskStatus.cancelled));
                    case 'reopen':
                      unawaited(_changeStatus(TaskStatus.todo));
                    case 'delete':
                      unawaited(_delete());
                  }
                },
                itemBuilder: (_) => [
                  if (_status == TaskStatus.todo)
                    PopupMenuItem(
                      value: 'cancel',
                      child: Text(l10n.taskActionCancelTask),
                    )
                  else
                    PopupMenuItem(
                      value: 'reopen',
                      child: Text(l10n.taskActionReopen),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.taskActionDelete),
                  ),
                ],
              ),
            TextButton(
              key: const Key('task_save_button'),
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
              key: const Key('task_title_field'),
              controller: _titleController,
              autofocus: isNew,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                hintText: l10n.taskTitleHint,
                border: InputBorder.none,
              ),
            ),
            TextField(
              key: const Key('task_description_field'),
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: l10n.taskDescriptionHint,
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: StSpacing.md),
            const Divider(height: 1),
            _row(
              icon: Icons.event_rounded,
              label: l10n.taskDueDateLabel,
              value: _dueDate == null
                  ? l10n.taskNotSet
                  : formatDueDate(context, _dueDate!, today),
              onTap: () => unawaited(_pickDate()),
              onClear: _dueDate == null ? null : () => _setDate(null),
              clearTooltip: l10n.taskClearDate,
              rowKey: const Key('task_date_row'),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: StSpacing.sm),
              child: Wrap(
                spacing: StSpacing.sm,
                children: [
                  ActionChip(
                    key: const Key('task_date_today'),
                    label: Text(l10n.dueToday),
                    onPressed: () => _setDate(today),
                  ),
                  ActionChip(
                    label: Text(l10n.dueTomorrow),
                    onPressed: () => _setDate(today.addDays(1)),
                  ),
                ],
              ),
            ),
            _row(
              icon: Icons.schedule_rounded,
              label: l10n.taskTimeLabel,
              value: _dueMinutes == null
                  ? l10n.taskNotSet
                  : formatMinutes(context, _dueMinutes!),
              onTap: () => unawaited(_pickTime()),
              onClear: _dueMinutes == null
                  ? null
                  : () => setState(() => _dueMinutes = null),
              clearTooltip: l10n.taskClearTime,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: StSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.taskDurationLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: StSpacing.sm),
                  Wrap(
                    spacing: StSpacing.sm,
                    runSpacing: StSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.taskNotSet),
                        selected: _plannedDurationMin == null,
                        onSelected: (_) =>
                            setState(() => _plannedDurationMin = null),
                      ),
                      for (final option in const [15, 30, 45, 60, 90, 120])
                        ChoiceChip(
                          key: Key('task_duration_$option'),
                          label: Text(formatDuration(l10n, option)),
                          selected: _plannedDurationMin == option,
                          onSelected: (_) =>
                              setState(() => _plannedDurationMin = option),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            _row(
              icon: Icons.repeat_rounded,
              label: l10n.taskRepeatLabel,
              value: _recurrence == null
                  ? l10n.repeatNone
                  : recurrenceLabel(l10n, _recurrence!),
              onTap: () => unawaited(_pickRecurrence()),
              rowKey: const Key('task_repeat_row'),
            ),
            _row(
              icon: Icons.notifications_none_rounded,
              label: l10n.taskRemindLabel,
              value: _remindAt == null
                  ? l10n.taskRemindNone
                  : formatWall(context, _remindAt!, today),
              onTap: () => unawaited(_pickReminder()),
              onClear: _remindAt == null
                  ? null
                  : () => setState(() => _remindAt = null),
              clearTooltip: l10n.taskRemindClear,
              rowKey: const Key('task_remind_row'),
            ),
            if (_dueDate != null)
              Padding(
                padding: const EdgeInsets.only(bottom: StSpacing.sm),
                child: Wrap(
                  spacing: StSpacing.sm,
                  children: [
                    ActionChip(
                      key: const Key('task_remind_at_due'),
                      label: Text(l10n.taskRemindAtDue),
                      onPressed: () => _remindBefore(Duration.zero),
                    ),
                    ActionChip(
                      label: Text(l10n.taskRemind10min),
                      onPressed: () => _remindBefore(const Duration(minutes: 10)),
                    ),
                    ActionChip(
                      label: Text(l10n.taskRemind1hour),
                      onPressed: () => _remindBefore(const Duration(hours: 1)),
                    ),
                    ActionChip(
                      label: Text(l10n.taskRemind1day),
                      onPressed: () => _remindBefore(const Duration(days: 1)),
                    ),
                  ],
                ),
              ),
            _row(
              icon: Icons.folder_outlined,
              label: l10n.taskCategoryLabel,
              value: category?.name ?? l10n.categoryNone,
              onTap: () => unawaited(_pickCategory()),
            ),
            const SizedBox(height: StSpacing.md),
            Text(
              l10n.taskPriorityLabel,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: StSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<TaskPriority>(
                showSelectedIcon: false,
                segments: [
                  for (final p in TaskPriority.values)
                    ButtonSegment(value: p, label: Text(priorityLabel(l10n, p))),
                ],
                selected: {_priority},
                onSelectionChanged: (value) =>
                    setState(() => _priority = value.first),
              ),
            ),
            const SizedBox(height: StSpacing.xl),
            Text(
              l10n.taskSubtasksLabel,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            for (final row in _subtasks)
              Row(
                key: ObjectKey(row),
                children: [
                  Checkbox(
                    value: row.isDone,
                    onChanged: (value) =>
                        setState(() => row.isDone = value ?? false),
                  ),
                  Expanded(
                    child: TextField(
                      controller: row.controller,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => _onChanged(),
                      decoration: InputDecoration(
                        hintText: l10n.taskSubtaskHint,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.taskRemoveSubtask,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => _removeSubtask(row),
                  ),
                ],
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('task_add_subtask'),
                onPressed: _addSubtask,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.taskAddSubtask),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    VoidCallback? onClear,
    String? clearTooltip,
    Key? rowKey,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: rowKey,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: scheme.onSurfaceVariant),
      title: Text(label),
      subtitle: Text(value),
      onTap: onTap,
      trailing: onClear == null
          ? null
          : IconButton(
              tooltip: clearTooltip,
              icon: const Icon(Icons.close_rounded),
              onPressed: onClear,
            ),
    );
  }
}
