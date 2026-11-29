import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/domain/goal.dart';

const int kAchievementTitleMax = 120;

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.achievedOn,
    required this.note,
    required this.goalId,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final LocalDate achievedOn;
  final String note;

  /// Цель, из которой создано достижение (может быть уже удалена).
  final String? goalId;
  final DateTime createdAt;
}

class AchievementDraft {
  const AchievementDraft({
    required this.achievedOn,
    this.id,
    this.title = '',
    this.description = '',
    this.note = '',
    this.goalId,
  });

  final String? id;
  final String title;
  final String description;
  final LocalDate achievedOn;
  final String note;
  final String? goalId;

  bool get isValid => title.trim().isNotEmpty;

  AchievementDraft copyWith({
    String? title,
    String? description,
    LocalDate? achievedOn,
    String? note,
  }) {
    return AchievementDraft(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      achievedOn: achievedOn ?? this.achievedOn,
      note: note ?? this.note,
      goalId: goalId,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AchievementDraft &&
      other.id == id &&
      other.title.trim() == title.trim() &&
      other.description.trim() == description.trim() &&
      other.achievedOn == achievedOn &&
      other.note.trim() == note.trim() &&
      other.goalId == goalId;

  @override
  int get hashCode => Object.hash(id, title.trim(), achievedOn, goalId);
}

/// Элемент ленты «Что я уже сделал»: достижение или выполненный этап.
sealed class FeedItem {
  const FeedItem(this.date);

  final LocalDate date;
}

class AchievementFeedItem extends FeedItem {
  // Не const: дата берётся из поля переданного объекта.
  AchievementFeedItem(this.achievement) : super(achievement.achievedOn);

  final Achievement achievement;
}

class MilestoneFeedItem extends FeedItem {
  const MilestoneFeedItem({
    required LocalDate date,
    required this.goalId,
    required this.goalTitle,
    required this.milestoneTitle,
  }) : super(date);

  final String goalId;
  final String goalTitle;
  final String milestoneTitle;
}

/// Лента: новые сверху; в один день достижения идут раньше этапов.
List<FeedItem> buildFeed(
  Iterable<Achievement> achievements,
  Iterable<Goal> goals,
) {
  final items = <FeedItem>[
    for (final a in achievements) AchievementFeedItem(a),
    for (final goal in goals)
      for (final m in goal.milestones)
        if (m.isDone && m.doneAt != null)
          MilestoneFeedItem(
            date: LocalDate.fromDateTime(m.doneAt!.toLocal()),
            goalId: goal.id,
            goalTitle: goal.title,
            milestoneTitle: m.title,
          ),
  ];
  int rank(FeedItem item) => item is AchievementFeedItem ? 0 : 1;
  items.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    return rank(a).compareTo(rank(b));
  });
  return items;
}
