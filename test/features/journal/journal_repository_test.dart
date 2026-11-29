import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/data/journal_repository_impl.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart'
    as domain;

void main() {
  late AppDatabase db;
  late JournalRepositoryImpl repository;
  late DateTime now;

  final day = LocalDate(2026, 11, 18);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 18, 10);
    repository = JournalRepositoryImpl(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<domain.JournalEntry>> all() => repository.watchEntries().first;

  domain.JournalDraft free(String body, {String title = '', int minutes = 615}) {
    return domain.JournalDraft(
      mode: domain.JournalMode.free,
      when: WallTime(day, minutes),
      title: title,
      body: body,
    );
  }

  domain.JournalDraft structured({
    LocalDate? date,
    List<domain.JournalAnswer>? answers,
    String? id,
  }) {
    return domain.JournalDraft(
      id: id,
      mode: domain.JournalMode.structured,
      when: WallTime(date ?? day, 1200),
      answers: answers ??
          const [
            domain.JournalAnswer(questionKey: 'feel', scale: 4, text: 'бодро'),
            domain.JournalAnswer(questionKey: 'went_well', text: 'тесты'),
          ],
    );
  }

  test('сохраняет свободную запись и читает её', () async {
    final id = await repository.save(free('Текст', title: ' Заголовок '));
    final entry = (await all()).single;
    expect(entry.id, id);
    expect(entry.title, 'Заголовок');
    expect(entry.body, 'Текст');
    expect(entry.mode, domain.JournalMode.free);
    expect(entry.date, day);
    expect(entry.when.minutes, 615);
    expect(entry.answers, isEmpty);
  });

  test('пустую запись сохранять нельзя', () async {
    expect(() => repository.save(free('  ')), throwsArgumentError);
  });

  test('редактирование меняет запись, а не создаёт новую', () async {
    final id = await repository.save(free('один'));
    await repository.save(free('два').withId(id));
    final entries = await all();
    expect(entries.length, 1);
    expect(entries.single.body, 'два');
  });

  test('структурная запись хранит ответы по вопросам', () async {
    final id = await repository.save(structured());
    final entry = (await repository.getEntry(id))!;
    expect(entry.isStructured, isTrue);
    expect(entry.answers.map((a) => a.questionKey), ['feel', 'went_well']);
    expect(entry.scaleFor(domain.StructuredQuestion.feel), 4);
    expect(entry.answerFor(domain.StructuredQuestion.wentWell)!.text, 'тесты');
    expect(entry.scaleFor(domain.StructuredQuestion.energy), isNull);
  });

  test('повторное сохранение заменяет ответы', () async {
    final id = await repository.save(structured());
    await repository.save(
      structured(
        id: id,
        answers: const [domain.JournalAnswer(questionKey: 'energy', scale: 2)],
      ),
    );
    final entry = (await repository.getEntry(id))!;
    expect(entry.answers.map((a) => a.questionKey), ['energy']);
  });

  test('вторые итоги дня на тот же день не принимаются', () async {
    final first = await repository.save(structured());
    await expectLater(
      repository.save(structured()),
      throwsA(
        isA<domain.StructuredEntryExistsException>()
            .having((e) => e.existingId, 'existingId', first),
      ),
    );
    // Свою же запись можно пересохранить, на другой день — создать новую.
    await repository.save(structured(id: first));
    await repository.save(structured(date: day.addDays(1)));
    expect((await all()).length, 2);
  });

  test('свободных записей в день может быть несколько', () async {
    await repository.save(free('a'));
    await repository.save(free('b'));
    expect((await all()).length, 2);
  });

  test('удаление скрывает запись, возврат показывает', () async {
    final id = await repository.save(free('a'));
    await repository.softDelete(id);
    expect(await all(), isEmpty);
    expect(await repository.getEntry(id), isNull);
    expect(await repository.restore(id), isTrue);
    expect((await all()).length, 1);
  });

  test('нельзя вернуть итоги дня, если на день уже есть другие', () async {
    final old = await repository.save(structured());
    await repository.softDelete(old);
    await repository.save(structured());
    expect(await repository.restore(old), isFalse);
    expect((await all()).length, 1);
  });

  test('удалённые итоги дня не мешают создать новые', () async {
    final old = await repository.save(structured());
    await repository.softDelete(old);
    await repository.save(structured());
    expect((await all()).single.id == old, isFalse);
  });

  test('очистка стирает старые удалённые записи вместе с ответами', () async {
    final id = await repository.save(structured());
    await repository.softDelete(id);
    final keep = await repository.save(free('жива'));

    now = now.add(const Duration(days: 31));
    final removed = await repository.purgeDeleted(
      olderThan: const Duration(days: 30),
    );
    expect(removed, 1);
    expect(await db.select(db.journalAnswers).get(), isEmpty);
    expect((await all()).single.id, keep);
  });
}
