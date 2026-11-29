import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/shared/models/recurrence.dart';

/// Напоминание: самостоятельное или привязанное к задаче.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.remindAt,
    required this.repeat,
    required this.isEnabled,
    required this.notificationId,
    this.taskId,
    this.taskActive = true,
  });

  final String id;

  /// Для привязанного — название задачи (всегда актуальное).
  final String title;

  /// Первое срабатывание по часам устройства.
  final WallTime remindAt;

  /// Повтор (только у самостоятельных). Служебное поле spawnedId не используется.
  final Recurrence? repeat;
  final bool isEnabled;
  final int notificationId;

  /// null — самостоятельное напоминание.
  final String? taskId;

  /// У привязанного: задача не выполнена, не отменена и не удалена.
  /// Для самостоятельного всегда true.
  final bool taskActive;

  bool get isLinked => taskId != null;

  /// Должно ли напоминание сейчас срабатывать.
  bool get isLive => isEnabled && taskActive;
}

enum ReminderDraftProblem { noTitle, repeatWithoutDays }

/// Что пользователь ввёл в редакторе самостоятельного напоминания.
class ReminderDraft {
  const ReminderDraft({
    this.id,
    this.title = '',
    required this.remindAt,
    this.repeat,
    this.isEnabled = true,
  });

  final String? id;
  final String title;
  final WallTime remindAt;
  final Recurrence? repeat;
  final bool isEnabled;

  ReminderDraftProblem? get problem {
    if (title.trim().isEmpty) return ReminderDraftProblem.noTitle;
    final rule = repeat;
    if (rule != null && !rule.isValid) {
      return ReminderDraftProblem.repeatWithoutDays;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderDraft &&
      other.id == id &&
      other.title == title &&
      other.remindAt == remindAt &&
      other.repeat == repeat &&
      other.isEnabled == isEnabled;

  @override
  int get hashCode => Object.hash(id, title, remindAt, repeat, isEnabled);
}
