import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/shell/app_shell.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/analytics/presentation/analytics_screen.dart';
import 'package:studytrack/features/analytics/presentation/tracker_detail_screen.dart';
import 'package:studytrack/features/analytics/presentation/trackers_screen.dart';
import 'package:studytrack/features/analytics/presentation/weekly_review_screen.dart';
import 'package:studytrack/features/goals/presentation/achievement_editor_screen.dart';
import 'package:studytrack/features/goals/presentation/goal_editor_screen.dart';
import 'package:studytrack/features/goals/presentation/goals_screen.dart';
import 'package:studytrack/features/home/presentation/home_screen.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/presentation/journal_calendar_screen.dart';
import 'package:studytrack/features/journal/presentation/journal_entry_screen.dart';
import 'package:studytrack/features/journal/presentation/journal_screen.dart';
import 'package:studytrack/features/journal/presentation/letter_compose_screen.dart';
import 'package:studytrack/features/journal/presentation/letter_read_screen.dart';
import 'package:studytrack/features/journal/presentation/letters_screen.dart';
import 'package:studytrack/features/notes/presentation/note_editor_screen.dart';
import 'package:studytrack/features/notes/presentation/notes_screen.dart';
import 'package:studytrack/features/reminders/presentation/reminder_editor_screen.dart';
import 'package:studytrack/features/reminders/presentation/reminders_screen.dart';
import 'package:studytrack/features/settings/presentation/settings_screen.dart';
import 'package:studytrack/features/tasks/presentation/planner/planner_screen.dart';
import 'package:studytrack/features/tasks/presentation/task_editor_screen.dart';
import 'package:studytrack/features/tasks/presentation/tasks_screen.dart';
import 'package:studytrack/features/trash/presentation/trash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // Пять вкладок. Каждая хранит своё состояние (прокрутку и т.д.).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.journal,
                builder: (context, state) => const JournalScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notes,
                builder: (context, state) => const NotesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.goals,
                builder: (context, state) => const GoalsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Экраны из бокового меню открываются поверх вкладок, со стрелкой «назад».
      GoRoute(
        path: AppRoutes.analytics,
        builder: (context, state) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.trackers,
        builder: (context, state) => const TrackersScreen(),
      ),
      GoRoute(
        path: AppRoutes.weeklyReview,
        builder: (context, state) => const WeeklyReviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.trackerPattern,
        builder: (context, state) =>
            TrackerDetailScreen(trackerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.trash,
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      // Цели и достижения: «/goals/new» раньше «/goals/:id».
      GoRoute(
        path: AppRoutes.goalNew,
        builder: (context, state) => const GoalEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.goalPattern,
        builder: (context, state) =>
            GoalEditorScreen(goalId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.achievementNew,
        builder: (context, state) => const AchievementEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.achievementPattern,
        builder: (context, state) => AchievementEditorScreen(
          achievementId: state.pathParameters['id'],
        ),
      ),
      // «Письмо себе»: «/letters/new» раньше «/letters/:id».
      GoRoute(
        path: AppRoutes.letters,
        builder: (context, state) => const LettersScreen(),
      ),
      GoRoute(
        path: AppRoutes.letterNew,
        builder: (context, state) => const LetterComposeScreen(),
      ),
      GoRoute(
        path: AppRoutes.letterPattern,
        builder: (context, state) =>
            LetterReadScreen(letterId: state.pathParameters['id']!),
      ),
      // Дневник: «/journal/entry/new» раньше «/journal/entry/:id».
      GoRoute(
        path: AppRoutes.journalCalendar,
        builder: (context, state) => const JournalCalendarScreen(),
      ),
      GoRoute(
        path: AppRoutes.journalEntryNewPath,
        builder: (context, state) {
          final params = state.uri.queryParameters;
          LocalDate? date;
          final raw = params['date'];
          if (raw != null) {
            try {
              date = LocalDate.parse(raw);
            } catch (_) {
              date = null;
            }
          }
          return JournalEntryScreen(
            mode: JournalMode.fromCode(params['mode'] ?? 'free'),
            initialDate: date,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.journalEntryEditPattern,
        builder: (context, state) {
          return JournalEntryScreen(entryId: state.pathParameters['id']);
        },
      ),
      // Порядок важен: «/notes/new» должен идти раньше «/notes/:id».
      GoRoute(
        path: AppRoutes.noteNew,
        builder: (context, state) => const NoteEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.noteEditPattern,
        builder: (context, state) {
          return NoteEditorScreen(noteId: state.pathParameters['id']);
        },
      ),
      GoRoute(
        path: AppRoutes.planner,
        builder: (context, state) => const PlannerScreen(),
      ),
      // Напоминания: все три пути раньше «/tasks/:id».
      GoRoute(
        path: AppRoutes.reminders,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: AppRoutes.reminderNew,
        builder: (context, state) => const ReminderEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.reminderEditPattern,
        builder: (context, state) {
          return ReminderEditorScreen(reminderId: state.pathParameters['id']);
        },
      ),
      // Так же: «/tasks/new» раньше «/tasks/:id».
      GoRoute(
        path: AppRoutes.taskNew,
        builder: (context, state) {
          // ?date=YYYY-MM-DD — новая задача сразу на этот день (из планировщика).
          final raw = state.uri.queryParameters['date'];
          LocalDate? date;
          if (raw != null) {
            try {
              date = LocalDate.parse(raw);
            } catch (_) {
              date = null;
            }
          }
          return TaskEditorScreen(initialDate: date);
        },
      ),
      GoRoute(
        path: AppRoutes.taskEditPattern,
        builder: (context, state) {
          return TaskEditorScreen(taskId: state.pathParameters['id']);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
