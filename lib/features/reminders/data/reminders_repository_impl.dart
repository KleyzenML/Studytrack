import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/database/notification_ids.dart';
import 'package:studytrack/core/utils/uuid.dart';
import 'package:studytrack/core/utils/wall_time.dart';
// Класс Reminder есть и в базе, и в домене, поэтому домен — с приставкой.
import 'package:studytrack/features/reminders/domain/reminder.dart' as domain;
import 'package:studytrack/features/reminders/domain/reminders_repository.dart';
import 'package:studytrack/shared/models/recurrence.dart';

class RemindersRepositoryImpl implements RemindersRepository {
  RemindersRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static WallTime? _parseWall(String raw) {
    try {
      return WallTime.parse(raw);
    } catch (_) {
      // Повреждённая запись не должна ронять экран: пропускаем её.
      return null;
    }
  }

  @override
  Stream<List<domain.Reminder>> watchReminders() {
    final query = _db.select(_db.reminders).join([
      leftOuterJoin(
        _db.tasks,
        _db.tasks.id.equalsExp(_db.reminders.taskId),
      ),
    ]);

    return query.watch().map((rows) {
      final result = <domain.Reminder>[];
      for (final row in rows) {
        final reminder = row.readTable(_db.reminders);
        final task = row.readTableOrNull(_db.tasks);

        // Привязанное к удалённой задаче скрываем.
        if (reminder.taskId != null && (task == null || task.deletedAt != null)) {
          continue;
        }
        final when = _parseWall(reminder.remindLocal);
        if (when == null) continue;

        result.add(
          domain.Reminder(
            id: reminder.id,
            title: task?.title ?? reminder.title,
            remindAt: when,
            repeat: Recurrence.tryParse(reminder.repeatRule),
            isEnabled: reminder.isEnabled,
            notificationId: reminder.notificationId,
            taskId: reminder.taskId,
            taskActive: task == null || task.status == 'todo',
          ),
        );
      }
      result.sort((a, b) {
        final byTime = a.remindAt.compareTo(b.remindAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
      return result;
    });
  }

  @override
  Future<domain.Reminder?> getReminder(String id) async {
    final all = await watchReminders().first;
    for (final reminder in all) {
      if (reminder.id == id) return reminder;
    }
    return null;
  }

  @override
  Future<String> save(domain.ReminderDraft draft) async {
    if (draft.problem != null) {
      throw ArgumentError('Напоминание нельзя сохранить: ${draft.problem}');
    }

    final now = _nowMs();
    final id = draft.id ?? newId();
    final title = draft.title.trim();
    final repeatJson = draft.repeat?.withSpawned(null).toJson();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.reminders)
            ..where((r) => r.id.equals(id)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.reminders).insert(
              RemindersCompanion.insert(
                id: id,
                title: title,
                remindLocal: draft.remindAt.toIso(),
                repeatRule: Value(repeatJson),
                isEnabled: Value(draft.isEnabled),
                notificationId: await nextNotificationId(_db),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(_db.reminders)..where((r) => r.id.equals(id))).write(
          RemindersCompanion(
            title: Value(title),
            remindLocal: Value(draft.remindAt.toIso()),
            repeatRule: Value(repeatJson),
            isEnabled: Value(draft.isEnabled),
            updatedAt: Value(now),
          ),
        );
      }
    });
    return id;
  }

  @override
  Future<void> setEnabled(String id, {required bool enabled}) async {
    await (_db.update(_db.reminders)..where((r) => r.id.equals(id))).write(
      RemindersCompanion(
        isEnabled: Value(enabled),
        updatedAt: Value(_nowMs()),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.reminders)..where((r) => r.id.equals(id))).go();
  }
}
