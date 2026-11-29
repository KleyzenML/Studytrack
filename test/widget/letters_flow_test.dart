import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';

// ignore: always_use_package_imports
import '../helpers/fake_letters_repository.dart';
// ignore: always_use_package_imports
import '../helpers/pump_app.dart';

final _today = LocalDate(2026, 11, 18);
final _now = DateTime(2026, 11, 18, 10);

Future<void> openLetters(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open_drawer_button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('drawer_letters')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('пустой список и переход к написанию', (tester) async {
    await pumpApp(tester, today: _today, letterClock: () => _now);
    await openLetters(tester);

    expect(find.text('No letters yet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('letters_write_button')));
    await tester.pumpAndSettle();
    expect(find.text('New letter'), findsOneWidget);
  });

  testWidgets('письмо запечатывается и появляется среди закрытых', (tester) async {
    final letters = FakeLettersRepository(clock: () => _now);
    await pumpApp(
      tester,
      today: _today,
      letters: letters,
      letterClock: () => _now,
    );
    await openLetters(tester);
    await tester.tap(find.byKey(const Key('letters_write_button')));
    await tester.pumpAndSettle();

    final seal = find.byKey(const Key('letter_seal_button'));
    expect(tester.widget<FilledButton>(seal).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('letter_title_field')),
      'Себе через месяц',
    );
    await tester.enterText(
      find.byKey(const Key('letter_body_field')),
      'Надеюсь, всё получилось',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('letter_preset_week')));
    await tester.pump();

    await tester.tap(seal);
    await tester.pumpAndSettle();
    expect(find.text('Seal this letter?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('letter_seal_confirm')));
    await tester.pumpAndSettle();

    expect(letters.letters.single.title, 'Себе через месяц');
    expect(letters.letters.single.openAt.date, LocalDate(2026, 11, 25));
    expect(find.text('Sealed'), findsOneWidget);
    expect(find.text('Себе через месяц'), findsOneWidget);
    // Текст письма нигде не показан.
    expect(find.text('Надеюсь, всё получилось'), findsNothing);
  });

  testWidgets('нельзя запечатать письмо с временем в прошлом', (tester) async {
    // Часы ушли вперёд: время по умолчанию (через месяц от «сегодня») уже прошло.
    await pumpApp(
      tester,
      today: _today,
      letterClock: () => DateTime(2027, 1, 1),
    );
    await openLetters(tester);
    await tester.tap(find.byKey(const Key('letters_write_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('letter_body_field')), 'Текст');
    await tester.pump();

    expect(find.byKey(const Key('letter_time_error')), findsOneWidget);
    final seal = find.byKey(const Key('letter_seal_button'));
    expect(tester.widget<FilledButton>(seal).onPressed, isNull);
  });

  testWidgets('закрытое письмо показывает замок, а не текст', (tester) async {
    final letters = FakeLettersRepository(clock: () => _now);
    final id = letters.add(
      body: 'Секретный текст',
      title: 'Закрыто',
      openAt: WallTime(LocalDate(2026, 12, 1), 540),
    );
    await pumpApp(
      tester,
      today: _today,
      letters: letters,
      letterClock: () => _now,
    );
    await openLetters(tester);

    await tester.tap(find.byKey(Key('letter_tile_$id')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('letter_locked_text')), findsOneWidget);
    expect(find.text('Секретный текст'), findsNothing);
  });

  testWidgets('готовое письмо читается и переходит в прочитанные', (tester) async {
    final letters = FakeLettersRepository(clock: () => _now);
    final id = letters.add(
      body: 'Привет из прошлого',
      title: 'Готово',
      openAt: WallTime(LocalDate(2026, 11, 10), 540),
    );
    await pumpApp(
      tester,
      today: _today,
      letters: letters,
      letterClock: () => _now,
    );
    await openLetters(tester);
    expect(find.text('Ready to read'), findsOneWidget);

    await tester.tap(find.byKey(Key('letter_tile_$id')));
    await tester.pumpAndSettle();
    expect(find.text('Привет из прошлого'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsWidgets);
    expect(find.text('Ready to read'), findsNothing);
  });

  testWidgets('досрочное удаление требует подтверждения', (tester) async {
    final letters = FakeLettersRepository(clock: () => _now);
    final id = letters.add(
      body: 'x',
      title: 'Удалить',
      openAt: WallTime(LocalDate(2026, 12, 1), 540),
    );
    await pumpApp(
      tester,
      today: _today,
      letters: letters,
      letterClock: () => _now,
    );
    await openLetters(tester);
    await tester.tap(find.byKey(Key('letter_tile_$id')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('letter_delete_button')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this letter?'), findsOneWidget);
    expect(letters.letters, isNotEmpty);

    await tester.tap(find.byKey(const Key('letter_delete_confirm')));
    await tester.pumpAndSettle();
    expect(letters.letters, isEmpty);
    expect(find.text('No letters yet'), findsOneWidget);
  });
}
