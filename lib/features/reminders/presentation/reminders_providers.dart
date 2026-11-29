import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/database/database_provider.dart';
import 'package:studytrack/core/notifications/notice_source.dart';
import 'package:studytrack/core/notifications/notification_providers.dart';
import 'package:studytrack/features/reminders/application/reminder_sync.dart';
import 'package:studytrack/features/reminders/data/reminders_repository_impl.dart';
import 'package:studytrack/features/reminders/domain/reminder.dart';
import 'package:studytrack/features/reminders/domain/reminders_repository.dart';

final remindersRepositoryProvider = Provider<RemindersRepository>((ref) {
  return RemindersRepositoryImpl(ref.watch(databaseProvider));
});

final allRemindersProvider = StreamProvider<List<Reminder>>((ref) {
  return ref.watch(remindersRepositoryProvider).watchReminders();
});

final reminderSyncProvider = Provider<ReminderSync>((ref) {
  final sync = ReminderSync(
    repository: ref.watch(remindersRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    extraSources: ref.watch(noticeSourcesProvider),
  );
  ref.onDispose(sync.dispose);
  return sync;
});
