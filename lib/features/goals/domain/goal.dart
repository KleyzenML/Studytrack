import 'package:studytrack/core/utils/local_date.dart';

/// Горизонт цели.
enum GoalHorizon {
  short,
  mid,
  long;

  String get code => name;

  static GoalHorizon fromCode(String code) {
    return GoalHorizon.values.firstWhere(
      (h) => h.code == code,
      orElse: () => GoalHorizon.short,
    );
  }
}

enum GoalStatus {
  active,
  achieved,
  paused,
  cancelled;

  String get code => name;

  static GoalStatus fromCode(String code) {
    return GoalStatus.values.firstWhere(
      (s) => s.code == code,
      orElse: () => GoalStatus.active,
    );
  }
}

const int kGoalTitleMax = 120;
const int kMilestoneTitleMax = 120;

class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.isDone,
    this.doneAt,
  });

  final String id;
  final String title;
  final bool isDone;

  /// Когда этап отмечен выполненным. null — не выполнен.
  final DateTime? doneAt;
}

/// Задача, привязанная к цели (только для показа).
class LinkedTask {
  const LinkedTask({
    required this.id,
    required this.title,
    required this.isDone,
  });

  final String id;
  final String title;
  final bool isDone;
}

class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.horizon,
    required this.deadline,
    required this.status,
    required this.manualProgress,
    required this.milestones,
    required this.linkedTasks,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final GoalHorizon horizon;
  final LocalDate? deadline;
  final GoalStatus status;

  /// Ручной прогресс 0..100; учитывается, только если нет этапов.
  final int? manualProgress;
  final List<Milestone> milestones;

  /// Заполнено только в `getGoal`; в списках пусто.
  final List<LinkedTask> linkedTasks;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class MilestoneDraft {
  const MilestoneDraft({this.id, this.title = '', this.isDone = false});

  /// null — новый этап.
  final String? id;
  final String title;
  final bool isDone;

  MilestoneDraft copyWith({String? title, bool? isDone}) {
    return MilestoneDraft(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MilestoneDraft &&
      other.id == id &&
      other.title.trim() == title.trim() &&
      other.isDone == isDone;

  @override
  int get hashCode => Object.hash(id, title.trim(), isDone);
}

class GoalDraft {
  const GoalDraft({
    this.id,
    this.title = '',
    this.description = '',
    this.horizon = GoalHorizon.short,
    this.deadline,
    this.status = GoalStatus.active,
    this.manualProgress,
    this.milestones = const [],
    this.linkedTaskIds = const [],
  });

  final String? id;
  final String title;
  final String description;
  final GoalHorizon horizon;
  final LocalDate? deadline;
  final GoalStatus status;
  final int? manualProgress;
  final List<MilestoneDraft> milestones;
  final List<String> linkedTaskIds;

  /// Этапы без пустых названий.
  List<MilestoneDraft> get cleanMilestones => [
        for (final m in milestones)
          if (m.title.trim().isNotEmpty)
            MilestoneDraft(id: m.id, title: m.title.trim(), isDone: m.isDone),
      ];

  /// Без повторов, порядок сохранён.
  List<String> get cleanLinkedTaskIds => [...{...linkedTaskIds}];

  /// Ручной прогресс приведён к 0..100.
  int? get cleanManualProgress {
    final value = manualProgress;
    if (value == null) return null;
    return value.clamp(0, 100);
  }

  bool get isValid => title.trim().isNotEmpty;

  GoalDraft copyWith({
    String? title,
    String? description,
    GoalHorizon? horizon,
    LocalDate? deadline,
    bool clearDeadline = false,
    GoalStatus? status,
    int? manualProgress,
    List<MilestoneDraft>? milestones,
    List<String>? linkedTaskIds,
  }) {
    return GoalDraft(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      horizon: horizon ?? this.horizon,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      status: status ?? this.status,
      manualProgress: manualProgress ?? this.manualProgress,
      milestones: milestones ?? this.milestones,
      linkedTaskIds: linkedTaskIds ?? this.linkedTaskIds,
    );
  }

  /// Для вопроса «есть ли несохранённые изменения».
  @override
  bool operator ==(Object other) {
    if (other is! GoalDraft) return false;
    if (other.id != id ||
        other.title.trim() != title.trim() ||
        other.description.trim() != description.trim() ||
        other.horizon != horizon ||
        other.deadline != deadline ||
        other.status != status ||
        other.cleanManualProgress != cleanManualProgress) {
      return false;
    }
    final a = cleanMilestones;
    final b = other.cleanMilestones;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    final la = cleanLinkedTaskIds;
    final lb = other.cleanLinkedTaskIds;
    if (la.length != lb.length) return false;
    for (var i = 0; i < la.length; i++) {
      if (la[i] != lb[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(id, title.trim(), horizon, status);
}
