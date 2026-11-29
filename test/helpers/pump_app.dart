import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;

import 'package:studytrack/app/app.dart';
import 'package:studytrack/core/backup/backup_providers.dart';
import 'package:studytrack/core/notifications/notification_providers.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/presentation/goals_providers.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';
import 'package:studytrack/features/journal/presentation/letters_providers.dart';
import 'package:studytrack/features/notes/presentation/notes_providers.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/domain/settings_repository.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';
import 'package:studytrack/features/reminders/presentation/reminders_providers.dart';
import 'package:studytrack/features/trash/presentation/trash_providers.dart';
import 'fake_backup.dart';
import 'fake_trash_repository.dart';
import 'package:studytrack/app/home_wiring.dart';
import 'package:studytrack/features/home/presentation/home_providers.dart';
import 'package:studytrack/features/analytics/presentation/analytics_providers.dart';
import 'fake_analytics_repository.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';

// Файлы-помощники лежат рядом, в папке test/helpers.
// ignore: always_use_package_imports
// ignore: always_use_package_imports
import 'fake_goals_repository.dart';
// ignore: always_use_package_imports
import 'fake_journal_repository.dart';
// ignore: always_use_package_imports
import 'fake_letters_repository.dart';
// ignore: always_use_package_imports
import 'fake_notes_repository.dart';
// ignore: always_use_package_imports
import 'fake_notification_scheduler.dart';
// ignore: always_use_package_imports
import 'fake_reminders_repository.dart';
// ignore: always_use_package_imports
import 'fake_tasks_repository.dart';

/// Хранилище настроек в памяти: в виджет-тестах база данных не нужна.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.saved = AppPreferences.defaults]);

  AppPreferences saved;

  @override
  Future<AppPreferences> load() async => saved;

  @override
  Future<void> save(AppPreferences preferences) async {
    saved = preferences;
  }
}

/// Запускает приложение целиком. Язык по умолчанию — английский, чтобы
/// тексты в тестах не зависели от настроек машины. Заметки хранятся в
/// памяти ([notes]); передайте свой экземпляр, чтобы подготовить данные
/// или проверить результат.
Future<FakeSettingsRepository> pumpApp(
  WidgetTester tester, {
  AppPreferences initial = const AppPreferences(
    themeMode: AppThemeMode.light,
    language: AppLanguage.en,
  ),
  FakeNotesRepository? notes,
  FakeJournalRepository? journal,
  FakeLettersRepository? letters,
  FakeGoalsRepository? goals,
  FakeAnalyticsRepository? analytics,
  FakeTrashRepository? trash,
  FakeBackupService? backup,
  FakeBackupFiles? backupFiles,
  FakeAchievementsRepository? achievements,
  DateTime Function()? letterClock,
  DateTime Function()? trashClock,
  FakeTasksRepository? tasks,
  FakeRemindersRepository? reminders,
  FakeNotificationScheduler? scheduler,
  LocalDate? today,
  DateTime? now,
}) async {
  // Стандартный экран тестов — 800x600: списки строятся лениво, и всё, что
  // ниже, просто не существует для тестов. Если тест не задал размер сам,
  // берём высокий экран, как у телефона.
  final logical = tester.view.physicalSize / tester.view.devicePixelRatio;
  if (logical == const Size(800, 600)) {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  final repository = FakeSettingsRepository(initial);
  final notesRepository = notes ?? FakeNotesRepository();
  final journalRepository = journal ?? FakeJournalRepository();
  final lettersRepository = letters ?? FakeLettersRepository();
  final goalsRepository = goals ?? FakeGoalsRepository();
  final achievementsRepository = achievements ?? FakeAchievementsRepository();
  final analyticsRepository = analytics ?? FakeAnalyticsRepository();
  final trashRepository = trash ?? FakeTrashRepository();
  final backupService = backup ?? FakeBackupService();
  final backupFilesFake = backupFiles ?? FakeBackupFiles();
  final tasksRepository = tasks ?? FakeTasksRepository();
  final remindersRepository = reminders ?? FakeRemindersRepository();
  final notificationScheduler = scheduler ?? FakeNotificationScheduler();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        initialPreferencesProvider.overrideWithValue(initial),
        notesRepositoryProvider.overrideWithValue(notesRepository),
        journalRepositoryProvider.overrideWithValue(journalRepository),
        lettersRepositoryProvider.overrideWithValue(lettersRepository),
        goalsRepositoryProvider.overrideWithValue(goalsRepository),
        trashRepositoryProvider.overrideWithValue(trashRepository),
        backupServiceProvider.overrideWithValue(backupService),
        backupFilesProvider.overrideWithValue(backupFilesFake),
        analyticsRepositoryProvider.overrideWithValue(analyticsRepository),
        if (trashClock != null) trashClockProvider.overrideWithValue(trashClock),
        achievementsRepositoryProvider.overrideWithValue(achievementsRepository),
        if (letterClock != null)
          letterClockProvider.overrideWithValue(letterClock),
        tasksRepositoryProvider.overrideWithValue(tasksRepository),
        remindersRepositoryProvider.overrideWithValue(remindersRepository),
        notificationSchedulerProvider.overrideWithValue(notificationScheduler),
        if (today != null) todayProvider.overrideWith(() => FixedToday(today)),
        homeDataProvider.overrideWith((ref) => ref.watch(appHomeDataProvider)),
        homeActionsProvider.overrideWith(
          (ref) => ref.watch(appHomeActionsProvider),
        ),
        homeNowProvider.overrideWith(
          () => FixedHomeNow(
            now ?? (today != null ? today.toDateTime().add(const Duration(hours: 9)) : DateTime.now()),
          ),
        ),
      ],
      child: const StudyTrackApp(),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

/// Фиксированное «сейчас» главного экрана для тестов.
class FixedHomeNow extends HomeNowController {
  FixedHomeNow(this._value);

  final DateTime _value;

  @override
  DateTime build() => _value;
}

/// Фиксированный «сегодня» для тестов.
class FixedToday extends TodayController {
  FixedToday(this._value);

  final LocalDate _value;

  @override
  LocalDate build() => _value;
}
