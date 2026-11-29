import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';

// ignore: always_use_package_imports
import '../helpers/fake_journal_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18);

JournalEntry sample(
  String id, {
  String title = '',
  String body = '',
  LocalDate? date,
  JournalMode mode = JournalMode.free,
  List<JournalAnswer> answers = const [],
}) {
  final time = DateTime.utc(2026, 11, 10, 12);
  return JournalEntry(
    id: id,
    mode: mode,
    title: title,
    body: body,
    when: WallTime(date ?? _today, 600),
    answers: answers,
    createdAt: time,
    updatedAt: time,
  );
}

Future<void> openJournal(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Journal'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('пустой дневник показывает подсказку', (tester) async {
    await pumpApp(tester, today: _today);
    await openJournal(tester);
    expect(find.text('No entries yet'), findsOneWidget);
  });

  testWidgets('создаёт свободную запись', (tester) async {
    final journal = FakeJournalRepository();
    await pumpApp(tester, journal: journal, today: _today);
    await openJournal(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal_new_free')));
    await tester.pumpAndSettle();

    // Пока пусто — «Сохранить» недоступна.
    final save = find.byKey(const Key('journal_save_button'));
    expect(tester.widget<TextButton>(save).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('journal_body_field')),
      'Хороший день',
    );
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(journal.visibleEntries.single.body, 'Хороший день');
    expect(find.text('Хороший день'), findsOneWidget);
  });

  testWidgets('итоги дня: оценка, ответ, пропуск остальных', (tester) async {
    final journal = FakeJournalRepository();
    await pumpApp(tester, journal: journal, today: _today);
    await openJournal(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal_new_structured')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('journal_scale_feel_4')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('journal_answer_went_well')),
      'Закончил этап',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('journal_save_button')));
    await tester.pumpAndSettle();

    final saved = journal.visibleEntries.single;
    expect(saved.isStructured, isTrue);
    expect(saved.answers.map((a) => a.questionKey), ['feel', 'went_well']);
    expect(saved.scaleFor(StructuredQuestion.feel), 4);
    expect(find.text('Mood 4/5'), findsOneWidget);
  });

  testWidgets('если итоги дня уже есть, открывается существующая запись', (tester) async {
    final journal = FakeJournalRepository(
      entries: [
        sample(
          's1',
          mode: JournalMode.structured,
          answers: const [JournalAnswer(questionKey: 'news', text: 'Новость')],
        ),
      ],
    );
    await pumpApp(tester, journal: journal, today: _today);
    await openJournal(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal_new_structured')));
    await tester.pumpAndSettle();

    // Редактор существующей записи: в поле уже есть ответ.
    expect(find.text('Новость'), findsOneWidget);
    expect(journal.visibleEntries.length, 1);
  });

  testWidgets('поиск и пустой результат', (tester) async {
    await pumpApp(
      tester,
      journal: FakeJournalRepository(
        entries: [
          sample('a', body: 'Прогулка в парке'),
          sample('b', body: 'Работа над проектом'),
        ],
      ),
      today: _today,
    );
    await openJournal(tester);

    await tester.enterText(
      find.byKey(const Key('journal_search_field')),
      'парк',
    );
    await tester.pumpAndSettle();
    expect(find.text('Прогулка в парке'), findsOneWidget);
    expect(find.text('Работа над проектом'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('journal_search_field')),
      'ничего такого',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('удаление из редактора и отмена', (tester) async {
    final journal = FakeJournalRepository(
      entries: [sample('a', body: 'Удалить меня')],
    );
    await pumpApp(tester, journal: journal, today: _today);
    await openJournal(tester);

    await tester.tap(find.text('Удалить меня'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal_delete_button')));
    await tester.pumpAndSettle();

    expect(journal.visibleEntries, isEmpty);
    expect(find.text('Entry deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(journal.visibleEntries.length, 1);
  });

  testWidgets('выход с несохранённым текстом спрашивает подтверждение', (tester) async {
    final journal = FakeJournalRepository();
    await pumpApp(tester, journal: journal, today: _today);
    await openJournal(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal_new_free')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('journal_body_field')), 'черновик');
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(journal.visibleEntries, isEmpty);
    expect(find.byKey(const Key('journal_body_field')), findsNothing);
  });

  testWidgets('календарь: точки на днях с записями и список дня', (tester) async {
    await pumpApp(
      tester,
      journal: FakeJournalRepository(
        entries: [
          sample('a', body: 'Сегодняшняя'),
          sample('b', body: 'Вчерашняя', date: LocalDate(2026, 11, 17)),
        ],
      ),
      today: _today,
    );
    await openJournal(tester);
    await tester.tap(find.byKey(const Key('open_journal_calendar')));
    await tester.pumpAndSettle();

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(const Key('journal_dot_2026-11-18')), findsOneWidget);
    expect(find.byKey(const Key('journal_dot_2026-11-17')), findsOneWidget);
    expect(find.byKey(const Key('journal_dot_2026-11-16')), findsNothing);
    expect(find.text('Сегодняшняя'), findsOneWidget);

    await tester.tap(find.byKey(const Key('journal_day_2026-11-17')));
    await tester.pumpAndSettle();
    expect(find.text('Вчерашняя'), findsOneWidget);
    expect(find.text('Сегодняшняя'), findsNothing);

    await tester.tap(find.byKey(const Key('journal_day_2026-11-16')));
    await tester.pumpAndSettle();
    expect(find.text('No entries on this day'), findsOneWidget);

    await tester.tap(find.byKey(const Key('journal_month_next')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
  });
}
