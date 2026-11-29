import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

String horizonLabel(AppLocalizations l10n, GoalHorizon horizon) {
  return switch (horizon) {
    GoalHorizon.short => l10n.goalHorizonShort,
    GoalHorizon.mid => l10n.goalHorizonMid,
    GoalHorizon.long => l10n.goalHorizonLong,
  };
}

String horizonSectionLabel(AppLocalizations l10n, GoalHorizon horizon) {
  return switch (horizon) {
    GoalHorizon.short => l10n.goalSectionShort,
    GoalHorizon.mid => l10n.goalSectionMid,
    GoalHorizon.long => l10n.goalSectionLong,
  };
}

String statusLabel(AppLocalizations l10n, GoalStatus status) {
  return switch (status) {
    GoalStatus.active => l10n.goalStatusActive,
    GoalStatus.achieved => l10n.goalStatusAchieved,
    GoalStatus.paused => l10n.goalStatusPaused,
    GoalStatus.cancelled => l10n.goalStatusCancelled,
  };
}
