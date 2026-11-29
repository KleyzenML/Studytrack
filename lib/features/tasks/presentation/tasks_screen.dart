import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/radii.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/tasks/domain/task.dart';
import 'package:studytrack/features/tasks/domain/task_query.dart';
import 'package:studytrack/features/tasks/presentation/task_category_actions.dart';
import 'package:studytrack/features/tasks/presentation/task_formatting.dart';
import 'package:studytrack/features/tasks/presentation/task_tile.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';
import 'package:studytrack/shared/models/category_item.dart';
import 'package:studytrack/shared/widgets/category_picker_sheet.dart';

/// Заголовок секции в плоском списке. [moveAllIds] — задачи, которые можно
/// перенести на сегодня одной кнопкой (секция «Ранее»).
class _Header {
  const _Header(this.title, {this.moveAllIds});

  final String title;
  final List<String>? moveAllIds;
}

/// Вкладка «Задачи»: активные по срокам, выполненные, отменённые.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with WidgetsBindingObserver {
  /// Только что смахнутые задачи: Dismissible обязан исчезнуть из дерева
  /// сразу, а база обновится чуть позже.
  final _pendingDelete = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
    }
  }

  void _openEditor([String? id]) {
    unawaited(
      context.push(id == null ? AppRoutes.taskNew : AppRoutes.taskEdit(id)),
    );
  }

  Future<void> _toggle(Task task) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(tasksRepositoryProvider);
    final today = ref.read(todayProvider);

    try {
      if (task.isTodo) {
        final next = await repository.setStatus(task.id, TaskStatus.done);
        if (!mounted) return;
        showUndoSnackBar(
          messenger,
          message: next == null
              ? l10n.taskCompleted
              : l10n.taskCompletedNext(formatDueDate(context, next, today)),
          actionLabel: l10n.actionUndo,
          onUndo: () =>
              unawaited(repository.setStatus(task.id, TaskStatus.todo)),
        );
      } else {
        await repository.setStatus(task.id, TaskStatus.todo);
      }
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  Future<void> _delete(Task task) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(tasksRepositoryProvider);

    setState(() => _pendingDelete.add(task.id));
    try {
      await repository.softDelete(task.id);
    } catch (_) {
      if (mounted) setState(() => _pendingDelete.remove(task.id));
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }

    showUndoSnackBar(
      messenger,
      message: l10n.taskDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () {
        if (mounted) setState(() => _pendingDelete.remove(task.id));
        unawaited(repository.restore(task.id));
      },
    );
  }

  Future<void> _moveToToday(List<String> ids) async {
    final today = ref.read(todayProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(tasksRepositoryProvider).reschedule(ids, today);
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  Future<void> _manageCategories() async {
    await showCategoryPicker(
      context,
      actions: taskCategoryActions(ref),
      selectable: false,
    );
  }

  List<Object> _activeEntries(AppLocalizations l10n, TaskSections sections) {
    bool visible(Task t) => !_pendingDelete.contains(t.id);
    final overdue = sections.overdue.where(visible).toList();
    final today = sections.today.where(visible).toList();
    final upcoming = sections.upcoming.where(visible).toList();
    final noDate = sections.noDate.where(visible).toList();
    final done = sections.doneToday.where(visible).toList();

    return [
      if (overdue.isNotEmpty) ...[
        _Header(
          l10n.tasksSectionOverdue,
          moveAllIds: [for (final t in overdue) t.id],
        ),
        ...overdue,
      ],
      if (today.isNotEmpty) ...[_Header(l10n.tasksSectionToday), ...today],
      if (upcoming.isNotEmpty) ...[
        _Header(l10n.tasksSectionUpcoming),
        ...upcoming,
      ],
      if (noDate.isNotEmpty) ...[_Header(l10n.tasksSectionNoDate), ...noDate],
      if (done.isNotEmpty) ...[_Header(l10n.tasksSectionDoneToday), ...done],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(taskTabProvider);
    final categoryId = ref.watch(effectiveTaskCategoryProvider);
    final categories =
        ref.watch(taskCategoriesProvider).value ?? const <CategoryItem>[];
    final categoryNames = {for (final c in categories) c.id: c.name};
    final today = ref.watch(todayProvider);

    final AsyncValue<List<Object>> entries;
    switch (tab) {
      case TaskTab.active:
        entries = ref
            .watch(taskSectionsProvider)
            .whenData((sections) => _activeEntries(l10n, sections));
      case TaskTab.done:
        entries = ref.watch(doneTasksProvider).whenData(
              (tasks) => <Object>[
                for (final t in tasks)
                  if (!_pendingDelete.contains(t.id)) t,
              ],
            );
      case TaskTab.cancelled:
        entries = ref.watch(cancelledTasksProvider).whenData(
              (tasks) => <Object>[
                for (final t in tasks)
                  if (!_pendingDelete.contains(t.id)) t,
              ],
            );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.tasksNewAction,
        onPressed: _openEditor,
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          _CategoryBar(
            categories: categories,
            selectedId: categoryId,
            onSelect: (id) =>
                ref.read(taskCategoryFilterProvider.notifier).select(id),
            onManage: () => unawaited(_manageCategories()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              0,
              StSpacing.screen,
              StSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<TaskTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: TaskTab.active,
                    label: Text(l10n.tasksTabActive),
                  ),
                  ButtonSegment(
                    value: TaskTab.done,
                    label: Text(l10n.tasksTabDone),
                  ),
                  ButtonSegment(
                    value: TaskTab.cancelled,
                    label: Text(l10n.tasksTabCancelled),
                  ),
                ],
                selected: {tab},
                onSelectionChanged: (value) =>
                    ref.read(taskTabProvider.notifier).select(value.first),
                  ),
                ),
                IconButton(
                  key: const Key('open_planner_button'),
                  tooltip: l10n.plannerTitle,
                  icon: const Icon(Icons.calendar_month_rounded),
                  onPressed: () => unawaited(context.push(AppRoutes.planner)),
                ),
                IconButton(
                  key: const Key('open_reminders_button'),
                  tooltip: l10n.remindersTitle,
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: () => unawaited(context.push(AppRoutes.reminders)),
                ),
              ],
            ),
          ),
          Expanded(
            child: entries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => StErrorState(
                message: l10n.tasksLoadError,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(allTasksProvider),
              ),
              data: (items) {
                if (items.isEmpty) return _empty(l10n, tab, categoryId);
                return _TaskList(
                  items: items,
                  today: today,
                  categoryNames: categoryNames,
                  onOpen: _openEditor,
                  onToggle: (task) => unawaited(_toggle(task)),
                  onDelete: (task) => unawaited(_delete(task)),
                  onMoveToToday: (ids) => unawaited(_moveToToday(ids)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l10n, TaskTab tab, String? categoryId) {
    if (categoryId != null) {
      return StEmptyState(
        icon: Icons.filter_alt_off_rounded,
        title: l10n.tasksNoResultsTitle,
        message: l10n.tasksNoResultsMessage,
        actionLabel: l10n.tasksShowAll,
        onAction: () =>
            ref.read(taskCategoryFilterProvider.notifier).select(null),
      );
    }
    switch (tab) {
      case TaskTab.active:
        return StEmptyState(
          icon: Icons.check_circle_rounded,
          title: l10n.tasksEmptyTitle,
          message: l10n.tasksEmptyMessage,
          actionLabel: l10n.tasksNewAction,
          onAction: _openEditor,
        );
      case TaskTab.done:
        return StEmptyState(
          icon: Icons.task_alt_rounded,
          title: l10n.tasksDoneEmptyTitle,
          message: l10n.tasksDoneEmptyMessage,
        );
      case TaskTab.cancelled:
        return StEmptyState(
          icon: Icons.cancel_outlined,
          title: l10n.tasksCancelledEmptyTitle,
          message: l10n.tasksCancelledEmptyMessage,
        );
    }
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
    required this.onManage,
  });

  final List<CategoryItem> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: StSpacing.screen,
          vertical: StSpacing.sm,
        ),
        children: [
          ChoiceChip(
            label: Text(l10n.tasksAllCategories),
            selected: selectedId == null,
            onSelected: (_) => onSelect(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: StSpacing.sm),
            ChoiceChip(
              label: Text(category.name),
              selected: selectedId == category.id,
              onSelected: (_) => onSelect(category.id),
            ),
          ],
          const SizedBox(width: StSpacing.sm),
          ActionChip(
            avatar: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.tasksManageCategories),
            onPressed: onManage,
          ),
        ],
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.items,
    required this.today,
    required this.categoryNames,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
    required this.onMoveToToday,
  });

  final List<Object> items;
  final LocalDate today;
  final Map<String, String> categoryNames;
  final void Function(String id) onOpen;
  final void Function(Task task) onToggle;
  final void Function(Task task) onDelete;
  final void Function(List<String> ids) onMoveToToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        StSpacing.screen,
        0,
        StSpacing.screen,
        96, // место под кнопку «+»
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        if (item is _Header) {
          final moveIds = item.moveAllIds;
          return Padding(
            padding: const EdgeInsets.only(top: StSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: StSpacing.sm),
                      child: Text(
                        item.title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                if (moveIds != null)
                  TextButton(
                    onPressed: () => onMoveToToday(moveIds),
                    child: Text(l10n.tasksMoveToToday),
                  ),
              ],
            ),
          );
        }

        final task = item as Task;
        return Padding(
          padding: const EdgeInsets.only(bottom: StSpacing.md),
          child: Dismissible(
            key: ValueKey(task.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDelete(task),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: StSpacing.xl),
              decoration: BoxDecoration(
                color: scheme.error,
                borderRadius: StRadii.lgAll,
              ),
              child: Icon(Icons.delete_outline_rounded, color: scheme.onError),
            ),
            child: TaskTile(
              task: task,
              today: today,
              categoryName: categoryNames[task.categoryId],
              onTap: () => onOpen(task.id),
              onToggleDone: () => onToggle(task),
            ),
          ),
        );
      },
    );
  }
}
