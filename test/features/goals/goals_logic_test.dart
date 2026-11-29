import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/goals/domain/goal_progress.dart';

final _created = DateTime.utc(2026, 11, 1);

Milestone ms(String id, {bool done = false, DateTime? doneAt}) => Milestone(
      id: id,
      title: 'Этап $id',
      isDone: done,
      doneAt: doneAt,
    );

Goal goal(
  String id, {
  List<Milestone> milestones = const [],
  int? manual,
  LocalDate? deadline,
  GoalStatus status = GoalStatus.active,
  GoalHorizon horizon = GoalHorizon.short,
  DateTime? createdAt,
}) {
  return Goal(
    id: id,
    title: 'Цель $id',
    description: '',
    horizon: horizon,
    deadline: deadline,
    status: status,
    manualProgress: manual,
    milestones: milestones,
    linkedTasks: const [],
    createdAt: createdAt ?? _created,
    updatedAt: _created,
  );
}

void main() {
  group('прогресс цели', () {
    test('по этапам: доля выполненных, с округлением', () {
      expect(
        goalProgress(goal('a', milestones: [ms('1', done: true), ms('2')])),
        50,
      );
      expect(
        goalProgress(
          goal('a', milestones: [ms('1', done: true), ms('2'), ms('3')]),
        ),
        33,
      );
      expect(
        goalProgress(
          goal(
            'a',
            milestones: [ms('1', done: true), ms('2', done: true), ms('3')],
          ),
        ),
        67,
      );
      expect(
        goalProgress(goal('a', milestones: [ms('1', done: true)])),
        100,
      );
    });

    test('этапы важнее ручного ввода', () {
      expect(
        goalProgress(goal('a', manual: 80, milestones: [ms('1')])),
        0,
      );
    });

    test('без этапов — ручной ввод, по умолчанию 0, в пределах 0..100', () {
      expect(goalProgress(goal('a')), 0);
      expect(goalProgress(goal('a', manual: 45)), 45);
      expect(goalProgress(goal('a', manual: 250)), 100);
      expect(goalProgress(goal('a', manual: -5)), 0);
    });

    test('привязанные задачи на процент не влияют', () {
      final withTasks = Goal(
        id: 'a',
        title: 'x',
        description: '',
        horizon: GoalHorizon.short,
        deadline: null,
        status: GoalStatus.active,
        manualProgress: null,
        milestones: [ms('1', done: true), ms('2')],
        linkedTasks: const [
          LinkedTask(id: 't1', title: 'a', isDone: true),
          LinkedTask(id: 't2', title: 'b', isDone: true),
        ],
        createdAt: _created,
        updatedAt: _created,
      );
      expect(goalProgress(withTasks), 50);
    });

    test('прогресс черновика считается так же', () {
      expect(
        draftProgress(
          const GoalDraft(
            title: 'x',
            milestones: [
              MilestoneDraft(title: 'a', isDone: true),
              MilestoneDraft(title: 'b'),
              MilestoneDraft(title: '  '), // пустой этап не считается
            ],
          ),
        ),
        50,
      );
      expect(
        draftProgress(const GoalDraft(title: 'x', manualProgress: 30)),
        30,
      );
    });
  });

  group('срок и порядок', () {
    final today = LocalDate(2026, 11, 20);

    test('просрочена только активная цель с прошедшим сроком', () {
      expect(isGoalOverdue(goal('a', deadline: LocalDate(2026, 11, 19)), today), isTrue);
      expect(isGoalOverdue(goal('a', deadline: today), today), isFalse);
      expect(isGoalOverdue(goal('a'), today), isFalse);
      expect(
        isGoalOverdue(
          goal('a', deadline: LocalDate(2026, 11, 1), status: GoalStatus.achieved),
          today,
        ),
        isFalse,
      );
    });

    test('сортировка: ближайший срок, потом без срока, потом по созданию', () {
      final sorted = filterGoals([
        goal('none-new', createdAt: DateTime.utc(2026, 11, 5)),
        goal('late', deadline: LocalDate(2026, 12, 31)),
        goal('none-old', createdAt: DateTime.utc(2026, 11, 2)),
        goal('soon', deadline: LocalDate(2026, 11, 25)),
      ], null);
      expect(sorted.map((g) => g.id), ['soon', 'late', 'none-old', 'none-new']);
    });

    test('фильтр по статусу и группировка по горизонтам', () {
      final goals = [
        goal('a'),
        goal('b', status: GoalStatus.paused),
        goal('c', horizon: GoalHorizon.long),
        goal('d', status: GoalStatus.achieved, horizon: GoalHorizon.mid),
      ];
      expect(filterGoals(goals, GoalStatus.active).map((g) => g.id), ['a', 'c']);
      expect(filterGoals(goals, null).length, 4);

      final groups = groupByHorizon(filterGoals(goals, null));
      expect(groups.keys.toList(), [
        GoalHorizon.short,
        GoalHorizon.mid,
        GoalHorizon.long,
      ]);
      expect(groupByHorizon(filterGoals(goals, GoalStatus.paused)).keys.toList(), [
        GoalHorizon.short,
      ]);
    });
  });

  group('черновик', () {
    test('название обязательно, этапы без пустых, задачи без повторов', () {
      const empty = GoalDraft(title: '  ');
      expect(empty.isValid, isFalse);

      const draft = GoalDraft(
        title: 'x',
        milestones: [MilestoneDraft(title: ' a '), MilestoneDraft(title: '')],
        linkedTaskIds: ['t1', 't2', 't1'],
        manualProgress: 140,
      );
      expect(draft.cleanMilestones.map((m) => m.title), ['a']);
      expect(draft.cleanLinkedTaskIds, ['t1', 't2']);
      expect(draft.cleanManualProgress, 100);
    });

    test('сравнение: пустой этап и пробелы не считаются изменением', () {
      const a = GoalDraft(title: 'x', milestones: [MilestoneDraft(title: 'a')]);
      const b = GoalDraft(
        title: ' x ',
        milestones: [MilestoneDraft(title: 'a'), MilestoneDraft(title: '')],
      );
      expect(a == b, isTrue);
      expect(
        a == a.copyWith(status: GoalStatus.paused),
        isFalse,
      );
    });
  });

  group('лента «Что я уже сделал»', () {
    test('достижения и выполненные этапы, новые сверху, достижения раньше этапов', () {
      final achievements = [
        Achievement(
          id: 'a1',
          title: 'Сдал экзамен',
          description: '',
          achievedOn: LocalDate(2026, 11, 10),
          note: '',
          goalId: null,
          createdAt: _created,
        ),
        Achievement(
          id: 'a2',
          title: 'Старое',
          description: '',
          achievedOn: LocalDate(2026, 10, 1),
          note: '',
          goalId: null,
          createdAt: _created,
        ),
      ];
      final goals = [
        goal(
          'g',
          milestones: [
            ms('1', done: true, doneAt: DateTime(2026, 11, 10, 12).toUtc()),
            ms('2', done: true, doneAt: DateTime(2026, 11, 15, 12).toUtc()),
            ms('3'), // не выполнен — в ленте нет
          ],
        ),
      ];
      final feed = buildFeed(achievements, goals);

      expect(feed.length, 4);
      expect(feed[0], isA<MilestoneFeedItem>()); // 15 ноября
      expect(feed[0].date, LocalDate(2026, 11, 15));
      expect(feed[1], isA<AchievementFeedItem>()); // 10 ноября, раньше этапа
      expect(feed[2], isA<MilestoneFeedItem>());
      expect((feed[3] as AchievementFeedItem).achievement.id, 'a2');
    });
  });
}
