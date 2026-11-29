import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/app/home_wiring.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/analytics/domain/tracker.dart';
import 'package:studytrack/features/goals/domain/achievement.dart';
import 'package:studytrack/features/goals/domain/goal.dart';
import 'package:studytrack/features/home/domain/home_data.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/tasks/domain/task.dart';

final _today = LocalDate(2026, 11, 15);
final _now = DateTime(2026, 11, 15, 9);
final _created = DateTime.utc(2026, 11, 1);

Task task(
  String id, {
  LocalDate? due,
  int? minutes,
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
}) {
  return Task(
    id: id,
    title: 'Задача $id',
    description: '',
    dueDate: due,
    dueMinutes: minutes,
    plannedDurationMin: null,
    priority: TaskPriority.medium,
    status: status,
    categoryId: null,
    recurrence: null,
    completedAt: completedAt,
    createdAt: _created,
    updatedAt: _created,
  );
}

Reminder reminder(
  String id,
  String at, {
  bool enabled = true,
  String? taskId,
  bool taskActive = true,
}) {
  return Reminder(
    id: id,
    title: 'Напоминание $id',
    remindAt: WallTime.parse(at),
    repeat: null,
    isEnabled: enabled,
    notificationId: 1,
    taskId: taskId,
    taskActive: taskActive,
  );
}

Goal goal(
  String id, {
  GoalStatus status = GoalStatus.active,
  LocalDate? deadline,
  int? manual,
  DateTime? created,
}) {
  return Goal(
    id: id,
    title: 'Цель $id',
    description: '',
    horizon: GoalHorizon.short,
    deadline: deadline,
    status: status,
    manualProgress: manual,
    milestones: const [],
    linkedTasks: const [],
    createdAt: created ?? _created,
    updatedAt: _created,
  );
}

Achievement achievement(String id, LocalDate on, {DateTime? created}) {
  return Achievement(
    id: id,
    title: 'Достижение $id',
    description: '',
    achievedOn: on,
    note: '',
    goalId: null,
    createdAt: created ?? _created,
  );
}

Tracker tracker(String id, String? key, {bool active = true}) {
  return Tracker(
    id: id,
    key: key,
    name: id,
    type: TrackerType.scale,
    unit: null,
    minValue: 1,
    maxValue: 5,
    isBuiltin: key != null,
    isActive: active,
    sortOrder: 0,
  );
}

HomeData build({
  String userName = '',
  List<Task> tasks = const [],
  List<Reminder> reminders = const [],
  List<Goal> goals = const [],
  List<Achievement> achievements = const [],
  List<Tracker> trackers = const [],
  List<TrackerEntry> entries = const [],
  int notes = 0,
  int journal = 0,
}) {
  return buildHomeData(
    now: _now,
    today: _today,
    userName: userName,
    tasks: tasks,
    reminders: reminders,
    goals: goals,
    achievements: achievements,
    trackers: trackers,
    todayEntries: entries,
    notesCount: notes,
    journalCount: journal,
  );
}

void main() {
  group('новый пользователь', () {
    test('нигде ничего нет — новый', () {
      expect(build().isNewUser, isTrue);
    });

    test('любая запись делает пользователя не новым', () {
      expect(build(notes: 1).isNewUser, isFalse);
      expect(build(journal: 1).isNewUser, isFalse);
      expect(build(tasks: [task('a')]).isNewUser, isFalse);
      expect(build(reminders: [reminder('r', '2026-11-16T10:00')]).isNewUser, isFalse);
      expect(build(goals: [goal('g')]).isNewUser, isFalse);
      expect(build(achievements: [achievement('a', _today)]).isNewUser, isFalse);
      expect(build(trackers: [tracker('t', 'mood')]).isNewUser, isFalse);
    });

    test('выключенные показатели пользователя новым не делают', () {
      expect(
        build(trackers: [tracker('t', 'mood', active: false)]).isNewUser,
        isTrue,
      );
    });

    test('имя обрезается по краям', () {
      expect(build(userName: '  Аня ').userName, 'Аня');
    });
  });

  group('задачи на сегодня', () {
    test('сегодняшние и просроченные, по порядку; завтра и без даты — нет', () {
      final home = build(
        tasks: [
          task('later', due: _today, minutes: 15 * 60),
          task('early', due: _today, minutes: 9 * 60),
          task('overdue', due: _today.addDays(-2)),
          task('tomorrow', due: _today.addDays(1)),
          task('nodate'),
        ],
      );
      expect([for (final t in home.openTasks) t.id], ['overdue', 'early', 'later']);
      expect(home.doneToday, 0);
      expect(home.totalToday, 3);
    });

    test('выполненные сегодня считаются, чужие дни и отменённые — нет', () {
      final home = build(
        tasks: [
          task('open', due: _today),
          task('done1', due: _today, status: TaskStatus.done, completedAt: DateTime(2026, 11, 15, 8)),
          task('done2', status: TaskStatus.done, completedAt: DateTime(2026, 11, 15, 7)),
          task('yesterday', status: TaskStatus.done, completedAt: DateTime(2026, 11, 14, 20)),
          task('cancelled', due: _today, status: TaskStatus.cancelled),
        ],
      );
      expect(home.openTasks.length, 1);
      expect(home.doneToday, 2);
      expect(home.totalToday, 3);
    });
  });

  group('ближайшее напоминание', () {
    test('самое раннее из будущих', () {
      final home = build(
        reminders: [
          reminder('late', '2026-11-16T10:00'),
          reminder('soon', '2026-11-15T14:30'),
          reminder('past', '2026-11-15T08:00'),
        ],
      );
      expect(home.nextReminder?.id, 'soon');
      expect(home.nextReminder?.when, WallTime.parse('2026-11-15T14:30'));
    });

    test('выключенные и с неактивной задачей пропускаются', () {
      final home = build(
        reminders: [
          reminder('off', '2026-11-15T10:00', enabled: false),
          reminder('done-task', '2026-11-15T11:00', taskId: 't', taskActive: false),
          reminder('ok', '2026-11-17T09:00'),
        ],
      );
      expect(home.nextReminder?.id, 'ok');
    });

    test('у привязанного к задаче запоминается задача', () {
      final home = build(reminders: [reminder('r', '2026-11-15T10:00', taskId: 'task-1')]);
      expect(home.nextReminder?.taskId, 'task-1');
    });

    test('нет будущих — блока нет', () {
      final home = build(reminders: [reminder('past', '2026-11-14T10:00')]);
      expect(home.nextReminder, isNull);
    });
  });

  group('настроение и энергия', () {
    test('только включённые показатели mood и energy, по порядку', () {
      final home = build(
        trackers: [
          tracker('e', 'energy'),
          tracker('m', 'mood'),
          tracker('s', 'sleep'),
          tracker('x', null),
        ],
      );
      expect([for (final s in home.scales) s.key], ['mood', 'energy']);
      expect(home.scales.first.min, 1);
      expect(home.scales.first.max, 5);
      expect(home.scales.first.value, isNull);
    });

    test('выключенные не показываются', () {
      final home = build(trackers: [tracker('m', 'mood', active: false)]);
      expect(home.scales, isEmpty);
    });

    test('подставляется значение за сегодня, чужой день игнорируется', () {
      final home = build(
        trackers: [tracker('m', 'mood'), tracker('e', 'energy')],
        entries: [
          TrackerEntry(id: '1', trackerId: 'm', date: _today, value: 4),
          TrackerEntry(id: '2', trackerId: 'e', date: _today.addDays(-1), value: 2),
        ],
      );
      expect(home.scales[0].value, 4);
      expect(home.scales[1].value, isNull);
    });
  });

  group('цели', () {
    test('только активные, не больше трёх, ближайший срок первым', () {
      final home = build(
        goals: [
          goal('nodeadline', manual: 10),
          goal('far', deadline: _today.addDays(100), manual: 20),
          goal('paused', status: GoalStatus.paused, deadline: _today),
          goal('near', deadline: _today.addDays(5), manual: 60),
          goal('mid', deadline: _today.addDays(30), manual: 30),
        ],
      );
      expect([for (final g in home.goals) g.id], ['near', 'mid', 'far']);
      expect(home.goals.first.progress, 60);
    });

    test('нет активных — блока нет', () {
      final home = build(goals: [goal('a', status: GoalStatus.achieved)]);
      expect(home.goals, isEmpty);
    });
  });

  group('последнее достижение', () {
    test('самое позднее по дате; при равенстве — созданное позже', () {
      final home = build(
        achievements: [
          achievement('old', _today.addDays(-10)),
          achievement('a', _today.addDays(-1), created: DateTime.utc(2026, 11, 2)),
          achievement('b', _today.addDays(-1), created: DateTime.utc(2026, 11, 3)),
        ],
      );
      expect(home.latestAchievement?.id, 'b');
      expect(home.latestAchievement?.date, _today.addDays(-1));
    });

    test('нет достижений — блока нет', () {
      expect(build().latestAchievement, isNull);
    });
  });
}
