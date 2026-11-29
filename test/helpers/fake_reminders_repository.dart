import 'dart:async';

import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminders_repository.dart';

/// Напоминания в памяти для виджет-тестов.
class FakeRemindersRepository implements RemindersRepository {
  FakeRemindersRepository({List<Reminder> reminders = const []}) {
    for (final r in reminders) {
      _items[r.id] = r;
    }
  }

  final _items = <String, Reminder>{};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;
  int saveCalls = 0;

  List<Reminder> get items => _items.values.toList();

  @override
  Stream<List<Reminder>> watchReminders() {
    return Stream<List<Reminder>>.multi((controller) {
      controller.add(items);
      final subscription = _changes.stream.listen((_) => controller.add(items));
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<Reminder?> getReminder(String id) async => _items[id];

  @override
  Future<String> save(ReminderDraft draft) async {
    if (draft.problem != null) throw ArgumentError('problem');
    saveCalls++;
    final id = draft.id ?? 'rem-${++_nextId}';
    _items[id] = Reminder(
      id: id,
      title: draft.title.trim(),
      remindAt: draft.remindAt,
      repeat: draft.repeat,
      isEnabled: draft.isEnabled,
      notificationId: _items[id]?.notificationId ?? _nextId + 100,
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> setEnabled(String id, {required bool enabled}) async {
    final r = _items[id];
    if (r == null) return;
    _items[id] = Reminder(
      id: r.id,
      title: r.title,
      remindAt: r.remindAt,
      repeat: r.repeat,
      isEnabled: enabled,
      notificationId: r.notificationId,
      taskId: r.taskId,
      taskActive: r.taskActive,
    );
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

WallTime wall(int y, int m, int d, int hour, [int minute = 0]) =>
    WallTime.fromDateTime(DateTime(y, m, d, hour, minute));
