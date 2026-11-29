import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/shared/models/recurrence.dart';

/// «Сегодня», «Завтра», «Вчера» или короткая дата. [today] передаётся
/// снаружи, чтобы подписи не зависели от часов устройства в тестах.
String formatDueDate(
  BuildContext context,
  LocalDate date,
  LocalDate today,
) {
  final l10n = AppLocalizations.of(context);
  final diff = today.daysUntil(date);
  if (diff == 0) return l10n.dueToday;
  if (diff == 1) return l10n.dueTomorrow;
  if (diff == -1) return l10n.dueYesterday;

  final material = MaterialLocalizations.of(context);
  final moment = date.toDateTime();
  return date.year == today.year
      ? material.formatShortMonthDay(moment)
      : material.formatShortDate(moment);
}

/// Время из минут от полуночи в формате устройства (24 ч или AM/PM).
String formatMinutes(BuildContext context, int minutes) {
  final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  return MaterialLocalizations.of(context).formatTimeOfDay(
    time,
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

String weekdayShort(AppLocalizations l10n, int weekday) {
  return switch (weekday) {
    1 => l10n.weekdayMon,
    2 => l10n.weekdayTue,
    3 => l10n.weekdayWed,
    4 => l10n.weekdayThu,
    5 => l10n.weekdayFri,
    6 => l10n.weekdaySat,
    _ => l10n.weekdaySun,
  };
}

/// Короткое описание повторения: «Каждый день», «Пн, Ср, Пт» и т.д.
String recurrenceLabel(AppLocalizations l10n, Recurrence rule) {
  switch (rule.type) {
    case RecurrenceType.daily:
      return l10n.repeatDaily;
    case RecurrenceType.weekly:
      return l10n.repeatWeekly;
    case RecurrenceType.monthly:
      return l10n.repeatMonthly;
    case RecurrenceType.weekdays:
      final days = rule.weekdays.toList()..sort();
      return days.map((d) => weekdayShort(l10n, d)).join(', ');
  }
}

/// Момент целиком: «Сегодня, 18:00».
String formatWall(BuildContext context, WallTime time, LocalDate today) {
  return '${formatDueDate(context, time.date, today)}, '
      '${formatMinutes(context, time.minutes)}';
}
