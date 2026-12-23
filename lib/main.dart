import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/app/app.dart';
import 'package:studytrack/app/home_wiring.dart';
import 'package:studytrack/app/notice_wiring.dart';
import 'package:studytrack/core/backup/backup_providers.dart';
import 'package:studytrack/core/backup/backup_files_factory.dart';
import 'package:studytrack/core/constants/retention.dart';
import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/desktop/desktop_shell.dart';
import 'package:studytrack/core/desktop/windows_autostart.dart';
import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/core/notifications/local_notification_scheduler.dart';
import 'package:studytrack/core/notifications/noop_notification_scheduler.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/core/notifications/notice_source.dart';
import 'package:studytrack/core/notifications/notification_providers.dart';
import 'package:studytrack/core/notifications/notification_taps.dart';
import 'package:studytrack/core/notifications/windows_notification_scheduler.dart';
import 'package:studytrack/core/platform/desktop_platform.dart';
import 'package:studytrack/features/analytics/data/analytics_repository_impl.dart';
import 'package:studytrack/features/home/presentation/home_providers.dart';
import 'package:studytrack/features/goals/data/achievements_repository_impl.dart';
import 'package:studytrack/features/goals/data/goals_repository_impl.dart';
import 'package:studytrack/features/journal/data/journal_repository_impl.dart';
import 'package:studytrack/features/notes/data/notes_repository_impl.dart';
import 'package:studytrack/features/settings/data/settings_repository_impl.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';
import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Открываем базу и читаем настройки ДО первого кадра: так приложение
  // сразу запускается с нужной темой и языком, без мигания.
  final database = AppDatabase.open();
  final preferences = await SettingsRepositoryImpl(database).load();

  // Окончательно стираем то, что лежит в удалённых дольше 30 дней.
  // Ошибка очистки не должна мешать запуску приложения.
  try {
    await NotesRepositoryImpl(database).purgeDeleted(
      olderThan: kDeletedRetention,
    );
  } catch (error) {
    debugPrint('Очистка удалённых заметок не удалась: ${error.runtimeType}');
  }

  try {
    await TasksRepositoryImpl(database).purgeDeleted(
      olderThan: kDeletedRetention,
    );
  } catch (error) {
    debugPrint('Очистка удалённых задач не удалась: ${error.runtimeType}');
  }

  try {
    await GoalsRepositoryImpl(database).purgeDeleted(
      olderThan: kDeletedRetention,
    );
    await AchievementsRepositoryImpl(database).purgeDeleted(
      olderThan: kDeletedRetention,
    );
  } catch (error) {
    debugPrint('Очистка удалённых целей не удалась: ${error.runtimeType}');
  }

  try {
    await JournalRepositoryImpl(database).purgeDeleted(
      olderThan: kDeletedRetention,
    );
  } catch (error) {
    debugPrint('Очистка удалённых записей дневника не удалась: ${error.runtimeType}');
  }

  // Встроенные показатели аналитики должны быть всегда (добавляем недостающие).
  try {
    await AnalyticsRepositoryImpl(database).ensureBuiltinTrackers();
  } catch (error) {
    debugPrint('Показатели аналитики не подготовлены: ${error.runtimeType}');
  }

  // Уведомления: инициализируем до первого кадра, чтобы не пропустить
  // нажатие, которым запустили приложение. Сбой не мешает запуску.
  final taps = NotificationTaps();
  // Браузер, macOS и Linux: уведомлений нет (пустая реализация).
  // Windows: свои таймеры, пока приложение запущено. Телефон: система.
  final NotificationScheduler scheduler = isWindowsPlatform
      ? WindowsNotificationScheduler()
      : hasNoNotifications
          ? const NoopNotificationScheduler()
          : LocalNotificationScheduler();
  try {
    await scheduler.init(
      onOpen: (payload) {
        taps.add(payload);
        // Программа может быть спрятана в трее: показываем окно.
        unawaited(showMainWindow());
      },
    );
  } catch (error) {
    debugPrint('Уведомления не запустились: ${error.runtimeType}');
  }

  // Окно и значок в трее (Windows): закрытие окна прячет программу.
  try {
    await setupDesktopShell(
      startMinimized: args.contains(WindowsAutostart.minimizedFlag),
    );
  } catch (error) {
    debugPrint('Трей не запустился: ${error.runtimeType}');
  }

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        backupFilesProvider.overrideWithValue(createPlatformBackupFiles()),
        initialPreferencesProvider.overrideWithValue(preferences),
        notificationSchedulerProvider.overrideWithValue(scheduler),
        notificationTapsProvider.overrideWithValue(taps),
        noticeSourcesProvider.overrideWith(
          (ref) => ref.watch(appNoticeSourcesProvider),
        ),
        homeDataProvider.overrideWith((ref) => ref.watch(appHomeDataProvider)),
        homeActionsProvider.overrideWith((ref) => ref.watch(appHomeActionsProvider)),
      ],
      child: const StudyTrackApp(),
    ),
  );
}
