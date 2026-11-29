import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/features/trash/domain/trash_item.dart';

import '../helpers/fake_trash_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  final now = DateTime.utc(2026, 11, 20, 12);

  TrashItem item(
    String id,
    String title, {
    TrashKind kind = TrashKind.note,
    int daysAgo = 1,
  }) =>
      TrashItem(
        kind: kind,
        id: id,
        title: title,
        deletedAt: now.subtract(Duration(days: daysAgo)),
      );

  Future<void> openTrash(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('open_drawer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer_trash')));
    await tester.pumpAndSettle();
  }

  testWidgets('пустая корзина показывает пояснение', (tester) async {
    await pumpApp(tester, trashClock: () => now);
    await openTrash(tester);

    expect(find.text('Trash is empty'), findsOneWidget);
    expect(find.byKey(const Key('trash_empty_button')), findsNothing);
  });

  testWidgets('список: название, вид и сколько осталось', (tester) async {
    final trash = FakeTrashRepository()
      ..add(item('1', 'Идея для проекта'))
      ..add(item('2', '', kind: TrashKind.task, daysAgo: 29));
    await pumpApp(tester, trash: trash, trashClock: () => now);
    await openTrash(tester);

    expect(find.text('Идея для проекта'), findsOneWidget);
    expect(find.text('Note · 29 days left'), findsOneWidget);
    expect(find.text('Untitled'), findsOneWidget);
    expect(find.text('Task · 1 day left'), findsOneWidget);
  });

  testWidgets('восстановить убирает запись и показывает сообщение',
      (tester) async {
    final trash = FakeTrashRepository()..add(item('1', 'Идея'));
    await pumpApp(tester, trash: trash, trashClock: () => now);
    await openTrash(tester);

    await tester.tap(find.byKey(const Key('trash_restore_note:1')));
    await tester.pumpAndSettle();

    expect(trash.restored, ['note:1']);
    expect(find.text('Restored'), findsOneWidget);
    expect(find.text('Trash is empty'), findsOneWidget);
  });

  testWidgets('если восстановить нельзя — запись остаётся, видно причину',
      (tester) async {
    final trash = FakeTrashRepository()
      ..restoreResult = RestoreResult.structuredDayTaken
      ..add(item('1', 'Дневник', kind: TrashKind.journal));
    await pumpApp(tester, trash: trash, trashClock: () => now);
    await openTrash(tester);

    await tester.tap(find.byKey(const Key('trash_restore_journal:1')));
    await tester.pumpAndSettle();

    expect(find.textContaining('already a structured entry'), findsOneWidget);
    expect(find.text('Дневник'), findsOneWidget);
  });

  testWidgets('удалить навсегда: отмена ничего не стирает, подтверждение стирает',
      (tester) async {
    final trash = FakeTrashRepository()..add(item('1', 'Идея'));
    await pumpApp(tester, trash: trash, trashClock: () => now);
    await openTrash(tester);

    await tester.tap(find.byKey(const Key('trash_delete_note:1')));
    await tester.pumpAndSettle();
    expect(find.text('Delete forever?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trash_dialog_cancel')));
    await tester.pumpAndSettle();
    expect(trash.items, hasLength(1));

    await tester.tap(find.byKey(const Key('trash_delete_note:1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trash_dialog_confirm')));
    await tester.pumpAndSettle();

    expect(trash.items, isEmpty);
    expect(find.text('Deleted forever'), findsOneWidget);
  });

  testWidgets('очистить корзину — только после подтверждения', (tester) async {
    final trash = FakeTrashRepository()
      ..add(item('1', 'Одно'))
      ..add(item('2', 'Другое', kind: TrashKind.goal));
    await pumpApp(tester, trash: trash, trashClock: () => now);
    await openTrash(tester);

    await tester.tap(find.byKey(const Key('trash_empty_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trash_dialog_cancel')));
    await tester.pumpAndSettle();
    expect(trash.items, hasLength(2));

    await tester.tap(find.byKey(const Key('trash_empty_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trash_dialog_confirm')));
    await tester.pumpAndSettle();

    expect(trash.items, isEmpty);
    expect(find.text('Trash emptied'), findsOneWidget);
  });
}
