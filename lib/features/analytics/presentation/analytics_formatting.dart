import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';

/// Название для пользователя: у встроенных — из локализации, у своих — как
/// ввёл пользователь.
String trackerName(AppLocalizations l10n, Tracker tracker) {
  if (!tracker.isBuiltin) return tracker.name;
  return switch (tracker.key) {
    'sleep' => l10n.trackerNameSleep,
    'mood' => l10n.trackerNameMood,
    'energy' => l10n.trackerNameEnergy,
    'water' => l10n.trackerNameWater,
    'activity' => l10n.trackerNameActivity,
    'social_media' => l10n.trackerNameSocialMedia,
    'study' => l10n.trackerNameStudy,
    _ => tracker.name,
  };
}

/// Единица измерения; у длительности её нет (время пишется «1 ч 30 мин»).
String? trackerUnit(AppLocalizations l10n, Tracker tracker) {
  if (tracker.type == TrackerType.duration ||
      tracker.type == TrackerType.boolean) {
    return null;
  }
  if (tracker.isBuiltin) {
    return switch (tracker.key) {
      'sleep' => l10n.unitHours,
      'water' => l10n.unitGlasses,
      _ => null,
    };
  }
  return tracker.unit;
}

/// Число с запятой или точкой по языку, без лишнего «,0».
String formatNumber(Locale locale, double value) {
  final rounded = (value * 10).round() / 10;
  return NumberFormat('0.#', locale.toString()).format(rounded);
}

String formatDurationMinutes(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.durationMinutes(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? l10n.durationHours(hours)
      : l10n.durationHoursMinutes(hours, rest);
}

/// Значение показателя в читаемом виде («6,5 ч», «1 ч 30 мин», «Да»).
String formatTrackerValue(BuildContext context, Tracker tracker, double value) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  switch (tracker.type) {
    case TrackerType.boolean:
      return value >= 0.5 ? l10n.answerYes : l10n.answerNo;
    case TrackerType.duration:
      return formatDurationMinutes(l10n, value.round());
    case TrackerType.scale:
      return formatNumber(locale, value);
    case TrackerType.number:
      final number = formatNumber(locale, value);
      final unit = trackerUnit(l10n, tracker);
      return unit == null ? number : '$number $unit';
  }
}

/// Подсказка о допустимых значениях для поля ввода.
String? valueRangeHint(BuildContext context, Tracker tracker) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  final min = tracker.minValue;
  final max = tracker.maxValue;
  if (min != null && max != null) {
    return l10n.valueRange(formatNumber(locale, min), formatNumber(locale, max));
  }
  return null;
}
