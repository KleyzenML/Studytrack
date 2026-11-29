import 'package:studytrack/features/analytics/domain/analytics_logic.dart';

/// Выполненный этап цели.
class ReviewMilestone {
  const ReviewMilestone({required this.goalTitle, required this.title});

  final String goalTitle;
  final String title;
}

/// Всё, что было за неделю: показатели, дела, достижения, мысли из дневника.
class WeeklyReview {
  const WeeklyReview({
    required this.range,
    this.summaries = const [],
    this.completedTasks = const [],
    this.milestones = const [],
    this.achievements = const [],
    this.proudOf = const [],
    this.improve = const [],
  });

  final DateRange range;
  final List<TrackerSummary> summaries;

  /// Названия выполненных задач (без подзадач).
  final List<String> completedTasks;
  final List<ReviewMilestone> milestones;
  final List<String> achievements;

  /// Ответы «чем горжусь» и «что хочу улучшить» из дневника.
  final List<String> proudOf;
  final List<String> improve;

  bool get hasTrackerData => summaries.any((s) => !s.stats.isEmpty);

  /// Нечего показывать — экран скажет об этом нейтрально.
  bool get isEmpty =>
      !hasTrackerData &&
      completedTasks.isEmpty &&
      milestones.isEmpty &&
      achievements.isEmpty &&
      proudOf.isEmpty &&
      improve.isEmpty;
}
