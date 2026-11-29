import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';

/// Сколько уведомлений одного напоминания можно держать «про запас»
/// (для повторяющихся). Номер каждого уведомления: id * 32 + k.
const int kNotificationsPerReminder = 32;

/// Следующий свободный номер уведомления. Вызывать внутри транзакции.
/// Ограничение: id * 32 должно умещаться в int32 Android, то есть id < 67 млн.
Future<int> nextNotificationId(AppDatabase db) async {
  final maxExpr = db.reminders.notificationId.max();
  final row = await (db.selectOnly(db.reminders)..addColumns([maxExpr])).getSingle();
  return (row.read(maxExpr) ?? 0) + 1;
}
