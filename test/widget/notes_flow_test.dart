import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';

// Из папки test/ помощников можно подключить только относительным путём.
// ignore: always_use_package_imports
import '../helpers/fake_notes_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

Note sampleNote(
  String id,
  String title, {
  String content = '',
  bool pinned = false,
  int minute = 0,
}) {
  final time = DateTime.utc(2026, 11, 10, 12, minute);
  return Note(
    id: id,
    title: title,
    content: content,
    categoryId: null,
    isPinned: pinned,
    tags: const [],
    createdAt: time,
    updatedAt: time,
  );
}

Future<void> openNotesTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Notes'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openEditor(WidgetTester tester) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
}

/// Выход из редактора кнопкой «назад» и ожидание записи в хранилище.
Future<void> leaveEditor(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tester.pump();
}

void main() {
  testWidgets('пустой список приглашает создать первую заметку',
      (tester) async {
    await pumpApp(tester);
    await openNotesTab(tester);

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Capture a thought in a couple of taps.'), findsOneWidget);
  });

  testWidgets('создание: заголовок и текст сохраняются при выходе',
      (tester) async {
    final notes = FakeNotesRepository();
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await openEditor(tester);
    await tester.enterText(
      find.byKey(const Key('note_title_field')),
      'Buy bread',
    );
    await tester.enterText(
      find.byKey(const Key('note_content_field')),
      'Wholegrain, two loaves',
    );
    await leaveEditor(tester);

    expect(notes.visibleNotes, hasLength(1));
    expect(notes.visibleNotes.single.title, 'Buy bread');
    expect(notes.visibleNotes.single.content, 'Wholegrain, two loaves');
    expect(find.text('Buy bread'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);
  });

  testWidgets('пустая заметка не сохраняется', (tester) async {
    final notes = FakeNotesRepository();
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await openEditor(tester);
    await tester.enterText(find.byKey(const Key('note_title_field')), '   ');
    await leaveEditor(tester);

    expect(notes.saveCalls, 0);
    expect(notes.visibleNotes, isEmpty);
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('автосохранение по таймеру не создаёт дубликатов',
      (tester) async {
    final notes = FakeNotesRepository();
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await openEditor(tester);
    await tester.enterText(find.byKey(const Key('note_title_field')), 'Plan');
    // Пауза дольше задержки автосохранения (0,7 с).
    await tester.pump(const Duration(milliseconds: 800));
    expect(notes.visibleNotes, hasLength(1));

    await tester.enterText(
      find.byKey(const Key('note_content_field')),
      'Step one',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await leaveEditor(tester);

    // Одна заметка, обновлённая вторым сохранением, а не две.
    expect(notes.visibleNotes, hasLength(1));
    expect(notes.visibleNotes.single.title, 'Plan');
    expect(notes.visibleNotes.single.content, 'Step one');
    expect(notes.saveCalls, 2);
  });

  testWidgets('редактирование существующей заметки', (tester) async {
    final notes = FakeNotesRepository(
      notes: [sampleNote('n1', 'Old title', content: 'Old text')],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await tester.tap(find.text('Old title'));
    await tester.pumpAndSettle();

    // Поля заполнены сохранёнными значениями.
    expect(find.text('Old text'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('note_title_field')),
      'New title',
    );
    await leaveEditor(tester);

    expect(notes.visibleNotes, hasLength(1));
    expect(notes.visibleNotes.single.id, 'n1');
    expect(notes.visibleNotes.single.title, 'New title');
    expect(notes.visibleNotes.single.content, 'Old text');
  });

  testWidgets('теги добавляются через запятую', (tester) async {
    final notes = FakeNotesRepository();
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await openEditor(tester);
    await tester.enterText(find.byKey(const Key('note_title_field')), 'Tagged');
    await tester.enterText(
      find.byKey(const Key('note_tag_field')),
      '#Work, Ideas,',
    );
    await tester.pump();
    await leaveEditor(tester);

    final tags = notes.visibleNotes.single.tags.map((t) => t.name).toList()
      ..sort();
    expect(tags, ['ideas', 'work']);
  });

  testWidgets('смахивание удаляет заметку, «Undo» возвращает', (tester) async {
    final notes = FakeNotesRepository(
      notes: [sampleNote('n1', 'Disposable', content: 'text')],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);
    expect(find.text('Disposable'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    // Ждём конца анимаций: пока SnackBar «въезжает», кнопка «Undo» ещё
    // не принимает нажатия.
    await tester.pumpAndSettle();

    expect(find.text('Disposable'), findsNothing);
    expect(notes.visibleNotes, isEmpty);
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(notes.visibleNotes, hasLength(1));
    expect(find.text('Disposable'), findsOneWidget);
  });

  testWidgets('закреплённая заметка поднимается наверх', (tester) async {
    final notes = FakeNotesRepository(
      notes: [
        sampleNote('a', 'Newest', minute: 30),
        sampleNote('b', 'Oldest', minute: 1),
      ],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Newest'), lessThan(top('Oldest')));

    await tester.tap(find.byTooltip('Pin note').last);
    await tester.pumpAndSettle();

    expect(top('Oldest'), lessThan(top('Newest')));
  });

  testWidgets('поиск находит заметки без учёта регистра и «ё»',
      (tester) async {
    final notes = FakeNotesRepository(
      notes: [
        sampleNote('a', 'Рецепт борща', content: 'Свёкла', minute: 2),
        sampleNote('b', 'Работа', content: 'Созвон', minute: 1),
      ],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await tester.enterText(
      find.byKey(const Key('notes_search_field')),
      'СВЕКЛА',
    );
    await tester.pumpAndSettle();

    expect(find.text('Рецепт борща'), findsOneWidget);
    expect(find.text('Работа'), findsNothing);
  });

  testWidgets('если ничего не найдено — «Clear filters» возвращает список',
      (tester) async {
    final notes = FakeNotesRepository(
      notes: [sampleNote('a', 'Alpha'), sampleNote('b', 'Beta')],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await tester.enterText(
      find.byKey(const Key('notes_search_field')),
      'zzz',
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing found'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
  });

  testWidgets('удаление из редактора закрывает его и даёт отменить',
      (tester) async {
    final notes = FakeNotesRepository(
      notes: [sampleNote('n1', 'From editor', content: 'text')],
    );
    await pumpApp(tester, notes: notes);
    await openNotesTab(tester);

    await tester.tap(find.text('From editor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();

    expect(notes.visibleNotes, isEmpty);
    // Вернулись к списку, а не остались в редакторе.
    expect(find.byKey(const Key('note_title_field')), findsNothing);
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(notes.visibleNotes, hasLength(1));
    expect(find.text('From editor'), findsOneWidget);
  });

  testWidgets('русский интерфейс списка заметок без переполнения',
      (tester) async {
    final notes = FakeNotesRepository(
      notes: [
        sampleNote(
          'a',
          'Очень длинное название заметки, которое точно не поместится в одну строку на узком экране',
          content: 'Длинный текст ' * 30,
        ),
      ],
    );
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      notes: notes,
      initial: const AppPreferences(
        themeMode: AppThemeMode.dark,
        language: AppLanguage.ru,
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Заметки'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Поиск по заметкам'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
