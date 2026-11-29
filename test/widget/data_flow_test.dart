import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/backup/backup_format.dart';
// ignore: always_use_package_imports
import '../helpers/fake_backup.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open_drawer_button')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
}

Future<void> tapData(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('экспорт: сначала предупреждение, затем системное меню', (tester) async {
    final service = FakeBackupService();
    final files = FakeBackupFiles();
    await pumpApp(tester, backup: service, backupFiles: files);
    await openSettings(tester);

    await tapData(tester, 'settings_backup_export');
    expect(find.text('Keep the backup file safe'), findsOneWidget);
    expect(service.exportCalls, 0);

    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    expect(service.exportCalls, 1);
    expect(files.sharedNames.single, matches(RegExp(r'^studytrack-backup-\d{4}-\d{2}-\d{2}\.json$')));
  });

  testWidgets('экспорт: отмена в предупреждении ничего не отправляет', (tester) async {
    final service = FakeBackupService();
    await pumpApp(tester, backup: service);
    await openSettings(tester);
    await tapData(tester, 'settings_backup_export');
    await tester.tap(find.byKey(const Key('data_dialog_cancel')));
    await tester.pumpAndSettle();
    expect(service.exportCalls, 0);
  });

  testWidgets('восстановление: выбор, подтверждение, замена', (tester) async {
    final service = FakeBackupService();
    final files = FakeBackupFiles(picked: '{"x":1}');
    await pumpApp(tester, backup: service, backupFiles: files);
    await openSettings(tester);

    await tapData(tester, 'settings_backup_restore');
    expect(find.text('Replace current data?'), findsOneWidget);
    expect(find.textContaining('notes 4, tasks 2'), findsOneWidget);
    expect(service.restored, isEmpty);

    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    expect(service.restored, ['{"x":1}']);
    expect(find.text('Data restored.'), findsOneWidget);
  });

  testWidgets('восстановление: отказ от выбора файла ничего не делает', (tester) async {
    final service = FakeBackupService();
    await pumpApp(tester, backup: service, backupFiles: FakeBackupFiles());
    await openSettings(tester);
    await tapData(tester, 'settings_backup_restore');
    expect(find.byKey(const Key('data_dialog_confirm')), findsNothing);
    expect(service.restored, isEmpty);
  });

  testWidgets('восстановление: плохой файл показывает понятную причину', (tester) async {
    final service = FakeBackupService(previewProblem: BackupProblem.newerVersion);
    await pumpApp(tester, backup: service, backupFiles: FakeBackupFiles(picked: 'x'));
    await openSettings(tester);
    await tapData(tester, 'settings_backup_restore');
    expect(find.textContaining('newer version of the app'), findsOneWidget);
    expect(service.restored, isEmpty);
  });

  testWidgets('восстановление: ошибка при замене сообщает, что данные не изменились', (tester) async {
    final service = FakeBackupService(restoreFails: true);
    await pumpApp(tester, backup: service, backupFiles: FakeBackupFiles(picked: 'x'));
    await openSettings(tester);
    await tapData(tester, 'settings_backup_restore');
    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    expect(find.textContaining('current data was not changed'), findsOneWidget);
  });

  testWidgets('удаление всего: нужны два подтверждения', (tester) async {
    final service = FakeBackupService();
    await pumpApp(tester, backup: service);
    await openSettings(tester);

    await tapData(tester, 'settings_delete_all');
    expect(find.text('Delete all data?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('This cannot be undone'), findsOneWidget);
    expect(service.deleteAllCalls, 0);

    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    expect(service.deleteAllCalls, 1);
    expect(find.text('All data deleted.'), findsOneWidget);
  });

  testWidgets('удаление всего: отказ на втором шаге ничего не стирает', (tester) async {
    final service = FakeBackupService();
    await pumpApp(tester, backup: service);
    await openSettings(tester);
    await tapData(tester, 'settings_delete_all');
    await tester.tap(find.byKey(const Key('data_dialog_confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data_dialog_cancel')));
    await tester.pumpAndSettle();
    expect(service.deleteAllCalls, 0);
  });
}
