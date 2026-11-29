import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/app_router.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/core/notifications/notification_providers.dart';
import 'package:studytrack/features/reminders/presentation/reminders_providers.dart';

/// Связывает уведомления с приложением: держит их в соответствии с базой
/// (при запуске и при возврате в приложение) и открывает нужный экран по
/// нажатию на уведомление.
class ReminderHost extends ConsumerStatefulWidget {
  const ReminderHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderHost> createState() => _ReminderHostState();
}

class _ReminderHostState extends ConsumerState<ReminderHost>
    with WidgetsBindingObserver {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    ref.read(reminderSyncProvider).start();
    _taps = ref.read(notificationTapsProvider).stream.listen(_open);

    // Приложение могли запустить нажатием на уведомление.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final payload =
            await ref.read(notificationSchedulerProvider).launchPayload();
        if (payload != null && mounted) _open(payload);
      } catch (_) {
        // Не получилось узнать — просто открываем приложение как обычно.
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Название канала уведомлений — на текущем языке приложения.
    final l10n = AppLocalizations.of(context);
    final scheduler = ref.read(notificationSchedulerProvider);
    unawaited(
      scheduler
          .setChannelText(
            name: l10n.notificationChannelName,
            description: l10n.notificationChannelDescription,
          )
          .catchError((Object _) {}),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_taps?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Время или пояс могли смениться, пока приложение было закрыто.
      unawaited(ref.read(reminderSyncProvider).resync());
      ref.invalidate(notificationStatusProvider);
    }
  }

  void _open(String payload) {
    final router = ref.read(routerProvider);
    if (payload.startsWith('task:')) {
      unawaited(router.push(AppRoutes.taskEdit(payload.substring(5))));
    } else if (payload.startsWith('reminder:')) {
      unawaited(router.push(AppRoutes.reminderEdit(payload.substring(9))));
    } else if (payload.startsWith('letter:')) {
      unawaited(router.push(AppRoutes.letter(payload.substring(7))));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
