import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/application/letter_notice_source.dart';
import 'package:studytrack/features/journal/data/letters_repository_impl.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/domain/letter_presets.dart';
import 'package:studytrack/features/reminders/application/reminder_sync.dart';

// ignore: always_use_package_imports
import '../../helpers/fake_letters_repository.dart';
// ignore: always_use_package_imports
import '../../helpers/fake_notification_scheduler.dart';
// ignore: always_use_package_imports
import '../../helpers/fake_reminders_repository.dart';

void main() {
  group('сроки', () {
    final today = LocalDate(2026, 1, 31);

    test('быстрые варианты', () {
      expect(presetDate(today, LetterPreset.week), LocalDate(2026, 2, 7));
      expect(presetDate(today, LetterPreset.month), LocalDate(2026, 2, 28));
      expect(presetDate(today, LetterPreset.threeMonths), LocalDate(2026, 4, 30));
      expect(presetDate(today, LetterPreset.year), LocalDate(2027, 1, 31));
    });

    test('29 февраля через год — 28 февраля', () {
      expect(
        presetDate(LocalDate(2028, 2, 29), LetterPreset.year),
        LocalDate(2029, 2, 28),
      );
    });
  });

  group('состояние письма', () {
    final letter = Letter(
      id: 'a',
      title: '',
      openAt: WallTime(LocalDate(2026, 12, 1), 540),
      notificationId: 2000000000,
      openedAt: null,
      createdAt: DateTime.utc(2026, 11, 1),
    );

    test('закрыто, готово, прочитано', () {
      expect(letter.stateAt(DateTime(2026, 11, 30)), LetterState.sealed);
      expect(letter.stateAt(DateTime(2026, 12, 1, 9)), LetterState.ready);
      final read = Letter(
        id: 'a',
        title: '',
        openAt: letter.openAt,
        notificationId: 2000000000,
        openedAt: DateTime.utc(2026, 12, 2),
        createdAt: letter.createdAt,
      );
      expect(read.stateAt(DateTime(2026, 11, 30)), LetterState.read);
    });
  });

  group('репозиторий', () {
    late AppDatabase db;
    late LettersRepositoryImpl repository;
    late DateTime now;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      now = DateTime(2026, 11, 18, 10);
      repository = LettersRepositoryImpl(db, clock: () => now);
    });

    tearDown(() async {
      await db.close();
    });

    LetterDraft draft({
      String body = 'Привет, будущий я',
      WallTime? openAt,
      String title = '',
    }) {
      return LetterDraft(
        body: body,
        title: title,
        openAt: openAt ?? WallTime(LocalDate(2026, 12, 18), 540),
      );
    }

    test('пустое письмо и время в прошлом не принимаются', () async {
      expect(() => repository.create(draft(body: '  ')), throwsArgumentError);
      await expectLater(
        repository.create(draft(openAt: WallTime(LocalDate(2026, 11, 18), 600))),
        throwsA(isA<LetterOpenTimeException>()),
      );
    });

    test('в списке нет текста, номера уведомлений уникальны', () async {
      await repository.create(draft(title: 'Первое'));
      await repository.create(draft());
      final letters = await repository.watchLetters().first;
      expect(letters.length, 2);
      expect(letters.every((l) => l.body == null), isTrue);
      expect(
        letters.map((l) => l.notificationId).toSet().length,
        2,
      );
      expect(
        letters.every((l) => l.notificationId >= kLetterNotificationBase),
        isTrue,
      );
    });

    test('пока время не пришло, текст не отдаётся и письмо не помечается прочитанным', () async {
      final id = await repository.create(draft());
      final letter = (await repository.open(id))!;
      expect(letter.body, isNull);
      expect(letter.openedAt, isNull);
    });

    test('когда время пришло, текст отдаётся, первое прочтение запоминается', () async {
      final id = await repository.create(draft());
      now = DateTime(2026, 12, 18, 9, 1);
      final first = (await repository.open(id))!;
      expect(first.body, 'Привет, будущий я');
      expect(first.openedAt, isNotNull);

      now = DateTime(2026, 12, 20);
      final second = (await repository.open(id))!;
      expect(second.openedAt, first.openedAt);
    });

    test('удаление стирает письмо, в том числе запечатанное', () async {
      final id = await repository.create(draft());
      await repository.delete(id);
      expect(await repository.open(id), isNull);
      expect(await repository.watchLetters().first, isEmpty);
    });

    test('неизвестное письмо — null', () async {
      expect(await repository.open('nope'), isNull);
    });
  });

  group('уведомления', () {
    final now = DateTime(2026, 11, 18, 10);

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('непрочитанное письмо получает уведомление без текста письма', () async {
      final letters = FakeLettersRepository(clock: () => now)
        ..add(
          body: 'секрет',
          title: 'Себе',
          openAt: WallTime(LocalDate(2026, 12, 1), 540),
        )
        ..add(
          body: 'прочитано',
          openAt: WallTime(LocalDate(2026, 12, 2), 540),
          openedAt: DateTime.utc(2026, 11, 10),
        );
      final source = LetterNoticeSource(
        repository: letters,
        texts: () => (title: 'Письмо себе', body: 'Готово'),
      );
      final notices = await source.watchNotices().first;

      expect(notices.length, 1);
      expect(notices.single.title, 'Письмо себе');
      expect(notices.single.body, 'Готово');
      expect(notices.single.payload, startsWith('letter:'));
      expect(notices.single.when, DateTime(2026, 12, 1, 9));
      expect(notices.single.body!.contains('секрет'), isFalse);
    });

    test('ReminderSync добавляет уведомления писем и отбрасывает прошедшие', () async {
      final letters = FakeLettersRepository(clock: () => now)
        ..add(body: 'a', openAt: WallTime(LocalDate(2026, 12, 1), 540))
        ..add(body: 'b', openAt: WallTime(LocalDate(2026, 11, 1), 540));
      final scheduler = FakeNotificationScheduler();
      final sync = ReminderSync(
        repository: FakeRemindersRepository(),
        scheduler: scheduler,
        extraSources: [
          LetterNoticeSource(
            repository: letters,
            texts: () => (title: 'T', body: 'B'),
          ),
        ],
        clock: () => now,
      )..start();
      await settle();
      await sync.resync();

      expect(scheduler.scheduled.length, 1);
      expect(scheduler.scheduled.single.when, DateTime(2026, 12, 1, 9));

      // Удалили письмо — уведомление снимается.
      await letters.delete(letters.letters.first.id);
      await settle();
      await sync.resync();
      expect(scheduler.scheduled, isEmpty);
      await sync.dispose();
    });
  });
}
