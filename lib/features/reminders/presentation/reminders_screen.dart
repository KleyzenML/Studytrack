import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/notifications/notification_providers.dart';
import 'package:studytrack/core/platform/desktop_platform.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminder_schedule.dart';
import 'package:studytrack/features/reminders/presentation/reminders_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';

/// Экран «Напоминания»: все напоминания, включение и выключение,
/// состояние разрешений и подсказки по надёжности.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen>
    with WidgetsBindingObserver {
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
    // Вернулись из системных настроек: разрешения могли измениться.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationStatusProvider);
    }
  }

  void _open(Reminder reminder) {
    final target = reminder.isLinked
        ? AppRoutes.taskEdit(reminder.taskId!)
        : AppRoutes.reminderEdit(reminder.id);
    unawaited(context.push(target));
  }

  Future<void> _toggle(Reminder reminder, bool enabled) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(remindersRepositoryProvider)
          .setEnabled(reminder.id, enabled: enabled);
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  Future<void> _sendTest() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationSchedulerProvider).showNow(
            title: l10n.remindersTestTitle,
            body: l10n.remindersTestBody,
          );
    } catch (_) {
      if (mounted) showMessageSnackBar(messenger, l10n.genericError);
    }
  }

  /// Подсказки по надёжности открываются по кнопке, а не висят на экране.
  Future<void> _showTips() async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            StSpacing.screen,
            0,
            StSpacing.screen,
            StSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.remindersReliableTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: StSpacing.md),
              Text(l10n.remindersReliableBody),
              const SizedBox(height: StSpacing.lg),
              OutlinedButton.icon(
                key: const Key('reminders_test_button'),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(_sendTest());
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(l10n.remindersTestAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reminders = ref.watch(allRemindersProvider);
    final status = ref.watch(notificationStatusProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.remindersTitle),
        actions: [
          IconButton(
            key: const Key('reminders_help_button'),
            tooltip: l10n.remindersReliableTitle,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => unawaited(_showTips()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.remindersNewAction,
        onPressed: () => unawaited(context.push(AppRoutes.reminderNew)),
        child: const Icon(Icons.add_alert_rounded),
      ),
      body: reminders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => StErrorState(
          message: l10n.remindersLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(allRemindersProvider),
        ),
        data: (items) {
          final now = DateTime.now();
          final today = LocalDate.fromDateTime(now);

          final upcoming = <Reminder>[];
          final off = <Reminder>[];
          for (final r in items) {
            (nextFire(r, now) != null ? upcoming : off).add(r);
          }
          upcoming.sort(
            (a, b) => nextFire(a, now)!.compareTo(nextFire(b, now)!),
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              StSpacing.sm,
              StSpacing.screen,
              96,
            ),
            children: [
              if (hasNoNotifications)
                _InfoCard(
                  key: const Key('web_reminders_note'),
                  title: l10n.remindersWebNoteTitle,
                  body: l10n.remindersWebNoteBody,
                ),
              if (notificationsOnlyWhileOpen)
                _InfoCard(
                  key: const Key('win_reminders_note'),
                  title: l10n.remindersWinNoteTitle,
                  body: l10n.remindersWinNoteBody,
                ),
              if (status != null && !status.notificationsAllowed)
                _PermissionCard(
                  key: const Key('perm_notifications'),
                  title: l10n.remindersPermNotifTitle,
                  body: l10n.remindersPermNotifBody,
                  action: l10n.remindersPermNotifAction,
                  onAction: () async {
                    await ref
                        .read(notificationSchedulerProvider)
                        .requestNotifications();
                    ref.invalidate(notificationStatusProvider);
                  },
                ),
              if (status != null && !status.exactAllowed)
                _PermissionCard(
                  key: const Key('perm_exact'),
                  title: l10n.remindersPermExactTitle,
                  body: l10n.remindersPermExactBody,
                  action: l10n.remindersPermExactAction,
                  onAction: () async {
                    await ref.read(notificationSchedulerProvider).requestExact();
                    ref.invalidate(notificationStatusProvider);
                  },
                ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: StSpacing.xl),
                  child: StEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: l10n.remindersEmptyTitle,
                    message: l10n.remindersEmptyMessage,
                    actionLabel: l10n.remindersNewAction,
                    onAction: () =>
                        unawaited(context.push(AppRoutes.reminderNew)),
                  ),
                ),
              if (upcoming.isNotEmpty) ...[
                _SectionTitle(l10n.remindersSectionUpcoming),
                for (final r in upcoming)
                  _ReminderTile(
                    reminder: r,
                    now: now,
                    today: today,
                    onTap: () => _open(r),
                    onToggle: (value) => unawaited(_toggle(r, value)),
                  ),
              ],
              if (off.isNotEmpty) ...[
                _SectionTitle(l10n.remindersSectionOff),
                for (final r in off)
                  _ReminderTile(
                    reminder: r,
                    now: now,
                    today: today,
                    onTap: () => _open(r),
                    onToggle: (value) => unawaited(_toggle(r, value)),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: StSpacing.lg, bottom: StSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Пояснение без кнопки: например, что в веб-версии нет уведомлений.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.md),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: StSpacing.xs),
              Text(
                body,
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    super.key,
  });

  final String title;
  final String body;
  final String action;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.md),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: StSpacing.xs),
              Text(
                body,
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
              const SizedBox(height: StSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: () => unawaited(onAction()),
                  child: Text(action),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.reminder,
    required this.now,
    required this.today,
    required this.onTap,
    required this.onToggle,
  });

  final Reminder reminder;
  final DateTime now;
  final LocalDate today;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final next = nextFire(reminder, now);
    final when = next != null
        ? l10n.reminderNext(formatWall(context, next, today))
        : !reminder.isEnabled
            ? l10n.reminderOff
            : !reminder.taskActive
                ? l10n.reminderTaskClosed
                : l10n.reminderFinished;

    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.md),
      child: StCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: StSpacing.lg,
          vertical: StSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: StSpacing.xs),
                  Wrap(
                    spacing: StSpacing.md,
                    runSpacing: StSpacing.xs,
                    children: [
                      Text(when, style: muted),
                      if (reminder.repeat != null)
                        Text(recurrenceLabel(l10n, reminder.repeat!), style: muted),
                      if (reminder.isLinked)
                        Text(l10n.reminderLinkedBadge, style: muted),
                    ],
                  ),
                ],
              ),
            ),
            Switch(
              key: Key('reminder_switch_${reminder.id}'),
              value: reminder.isEnabled,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}
