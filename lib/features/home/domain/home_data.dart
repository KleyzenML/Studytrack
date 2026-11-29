import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';

/// Сколько задач показываем на главном экране; остальные — «ещё N».
const int kHomeMaxTasks = 5;

/// Сколько целей показываем на главном экране.
const int kHomeMaxGoals = 3;

/// Часть суток для приветствия.
enum DayPart { morning, afternoon, evening, night }

DayPart dayPartOf(DateTime now) {
  final hour = now.hour;
  if (hour >= 5 && hour < 12) return DayPart.morning;
  if (hour >= 12 && hour < 18) return DayPart.afternoon;
  if (hour >= 18 && hour < 23) return DayPart.evening;
  return DayPart.night;
}

/// Невыполненная задача на сегодня (или с прошедшим сроком).
class HomeTask {
  const HomeTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.dueMinutes,
  });

  final String id;
  final String title;
  final LocalDate? dueDate;

  /// Время суток в минутах от полуночи; null — без времени.
  final int? dueMinutes;
}

class HomeReminder {
  const HomeReminder({
    required this.id,
    required this.title,
    required this.when,
    required this.taskId,
  });

  final String id;
  final String title;
  final WallTime when;

  /// У напоминания, привязанного к задаче, — id задачи.
  final String? taskId;
}

/// Показатель «настроение» или «энергия» за сегодня (шкала).
class HomeScale {
  const HomeScale({
    required this.trackerId,
    required this.key,
    required this.min,
    required this.max,
    required this.value,
  });

  final String trackerId;

  /// mood или energy.
  final String key;
  final int min;
  final int max;

  /// Значение за сегодня; null — ещё не отмечено.
  final int? value;
}

class HomeGoal {
  const HomeGoal({
    required this.id,
    required this.title,
    required this.progress,
  });

  final String id;
  final String title;

  /// 0..100.
  final int progress;
}

class HomeAchievement {
  const HomeAchievement({
    required this.id,
    required this.title,
    required this.date,
  });

  final String id;
  final String title;
  final LocalDate date;
}

/// Всё, что нужно главному экрану. Только реальные данные пользователя.
class HomeData {
  const HomeData({
    required this.now,
    required this.today,
    required this.userName,
    required this.isNewUser,
    this.openTasks = const [],
    this.doneToday = 0,
    this.nextReminder,
    this.scales = const [],
    this.goals = const [],
    this.latestAchievement,
  });

  final DateTime now;
  final LocalDate today;

  /// Имя из настроек; пустая строка — не задано.
  final String userName;

  /// Ничего ещё не создано: вместо панели показываем «С чего начнём?».
  final bool isNewUser;

  /// Невыполненные задачи на сегодня и с прошедшим сроком, по порядку.
  final List<HomeTask> openTasks;

  /// Сколько задач выполнено сегодня.
  final int doneToday;
  final HomeReminder? nextReminder;
  final List<HomeScale> scales;
  final List<HomeGoal> goals;
  final HomeAchievement? latestAchievement;

  int get totalToday => openTasks.length + doneToday;
}

/// Что можно сделать прямо с главного экрана.
abstract interface class HomeActions {
  /// Отмечает задачу выполненной.
  Future<void> completeTask(String taskId);

  /// Записывает оценку (настроение или энергия) за сегодня.
  Future<void> setScale(String trackerId, int value);
}
