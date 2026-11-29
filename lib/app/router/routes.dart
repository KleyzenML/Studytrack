import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';

/// Все пути приложения в одном месте.
abstract final class AppRoutes {
  // Вкладки нижней панели
  static const String home = '/home';
  static const String journal = '/journal';
  static const String notes = '/notes';
  static const String tasks = '/tasks';
  static const String goals = '/goals';

  // Экраны из бокового меню
  static const String analytics = '/analytics';
  // Аналитика: пути с фиксированным словом раньше путей с :id.
  static const String trackers = '/analytics/trackers';
  static const String weeklyReview = '/analytics/weekly-review';
  static const String trackerPattern = '/analytics/tracker/:id';
  static String tracker(String id) => '/analytics/tracker/$id';
  static const String settings = '/settings';
  static const String trash = '/trash';

  // Дневник: календарь и редактор записи (поверх вкладок).
  // «/journal/entry/new» раньше «/journal/entry/:id».
  static const String journalCalendar = '/journal/calendar';
  static const String journalEntryNewPath = '/journal/entry/new';
  static const String journalEntryEditPattern = '/journal/entry/:id';
  static String journalEntry(String id) => '/journal/entry/$id';
  static String journalNew(JournalMode mode, LocalDate date) =>
      '/journal/entry/new?mode=${mode.code}&date=${date.toIso()}';

  /// Новая свободная запись за [date] — для быстрых действий главного экрана.
  static String journalNewFree(LocalDate date) =>
      journalNew(JournalMode.free, date);

  // Цели и достижения (поверх вкладок). «/goals/new» раньше «/goals/:id».
  static const String goalNew = '/goals/new';
  static const String goalPattern = '/goals/:id';
  static String goal(String id) => '/goals/$id';
  static const String achievementNew = '/achievements/new';
  static const String achievementPattern = '/achievements/:id';
  static String achievement(String id) => '/achievements/$id';

  // «Письмо себе» (из бокового меню). «/letters/new» раньше «/letters/:id».
  static const String letters = '/letters';
  static const String letterNew = '/letters/new';
  static const String letterPattern = '/letters/:id';
  static String letter(String id) => '/letters/$id';

  // Редактор заметки (открывается поверх вкладок, на весь экран)
  static const String noteNew = '/notes/new';
  static const String noteEditPattern = '/notes/:id';
  static String noteEdit(String id) => '/notes/$id';

  // Планировщик: «/tasks/planner» раньше «/tasks/:id».
  static const String planner = '/tasks/planner';

  // Напоминания. Пути идут раньше «/tasks/:id», иначе «reminders»
  // сойдёт за идентификатор задачи.
  static const String reminders = '/tasks/reminders';
  static const String reminderNew = '/tasks/reminders/new';
  static const String reminderEditPattern = '/tasks/reminders/:id';
  static String reminderEdit(String id) => '/tasks/reminders/$id';

  // Редактор задачи (так же поверх вкладок)
  static const String taskNew = '/tasks/new';
  static const String taskEditPattern = '/tasks/:id';
  static String taskEdit(String id) => '/tasks/$id';
}
