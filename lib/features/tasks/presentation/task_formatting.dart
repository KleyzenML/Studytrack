import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

// Подписи дат и повтора общие для задач и напоминаний (лежат в shared),
// здесь оставлен реэкспорт, чтобы экраны задач ничего не меняли.
export 'package:studytrack/shared/formatting/date_formatting.dart';

String priorityLabel(AppLocalizations l10n, TaskPriority priority) {
  return switch (priority) {
    TaskPriority.low => l10n.priorityLow,
    TaskPriority.medium => l10n.priorityMedium,
    TaskPriority.high => l10n.priorityHigh,
  };
}

String problemText(AppLocalizations l10n, TaskDraftProblem problem) {
  return switch (problem) {
    TaskDraftProblem.noTitle => l10n.taskProblemNoTitle,
    TaskDraftProblem.timeWithoutDate => l10n.taskProblemTimeWithoutDate,
    TaskDraftProblem.repeatWithoutDate => l10n.taskProblemRepeatWithoutDate,
    TaskDraftProblem.repeatWithoutDays => l10n.taskProblemRepeatWithoutDays,
  };
}

/// Длительность: «45 мин», «1 ч», «1 ч 30 мин».
String formatDuration(AppLocalizations l10n, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return l10n.durationMinutes(rest);
  if (rest == 0) return l10n.durationHours(hours);
  return l10n.durationHoursMinutes(hours, rest);
}

/// Конец отрезка в минутах от полуночи (может выйти за 24:00).
int endMinutes(int start, int duration) => start + duration;
