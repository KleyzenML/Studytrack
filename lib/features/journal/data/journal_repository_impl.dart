import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/uuid.dart';
import 'package:studytrack/core/utils/wall_time.dart';
// Классы базы называются так же (JournalEntry, JournalAnswer), поэтому
// доменные типы подключены с приставкой domain.
import 'package:studytrack/features/journal/domain/journal_entry.dart'
    as domain;
import 'package:studytrack/features/journal/domain/journal_repository.dart';

/// Хранит записи дневника в таблицах journal_entries и journal_answers.
class JournalRepositoryImpl implements JournalRepository {
  JournalRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  @override
  Stream<List<domain.JournalEntry>> watchEntries() {
    final query = _db.select(_db.journalEntries).join([
      leftOuterJoin(
        _db.journalAnswers,
        _db.journalAnswers.entryId.equalsExp(_db.journalEntries.id),
      ),
    ])
      ..where(_db.journalEntries.deletedAt.isNull());
    return query.watch().map(_groupRows);
  }

  List<domain.JournalEntry> _groupRows(List<TypedResult> rows) {
    final entries = <String, JournalEntry>{};
    final answers = <String, List<domain.JournalAnswer>>{};
    for (final row in rows) {
      final entry = row.readTable(_db.journalEntries);
      entries[entry.id] = entry;
      final list = answers.putIfAbsent(entry.id, () => <domain.JournalAnswer>[]);
      final answer = row.readTableOrNull(_db.journalAnswers);
      if (answer != null) list.add(_answerToDomain(answer));
    }
    return [
      for (final entry in entries.values)
        _toDomain(entry, _sortedAnswers(answers[entry.id]!)),
    ];
  }

  List<domain.JournalAnswer> _sortedAnswers(List<domain.JournalAnswer> list) {
    int rank(domain.JournalAnswer a) {
      final question = domain.StructuredQuestion.fromKey(a.questionKey);
      return question?.index ?? 99;
    }

    return [...list]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  domain.JournalAnswer _answerToDomain(JournalAnswer row) {
    return domain.JournalAnswer(
      questionKey: row.questionKey,
      scale: row.scaleValue,
      text: row.answerText,
    );
  }

  domain.JournalEntry _toDomain(
    JournalEntry row,
    List<domain.JournalAnswer> answers,
  ) {
    final local = _fromMs(row.entryAt).toLocal();
    return domain.JournalEntry(
      id: row.id,
      mode: domain.JournalMode.fromCode(row.mode),
      title: row.title ?? '',
      body: row.body ?? '',
      when: WallTime(
        LocalDate.parse(row.entryDate),
        local.hour * 60 + local.minute,
      ),
      answers: answers,
      createdAt: _fromMs(row.createdAt),
      updatedAt: _fromMs(row.updatedAt),
    );
  }

  @override
  Future<domain.JournalEntry?> getEntry(String id) async {
    final row = await (_db.select(_db.journalEntries)
          ..where((e) => e.id.equals(id) & e.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    final answerRows = await (_db.select(_db.journalAnswers)
          ..where((a) => a.entryId.equals(id)))
        .get();
    return _toDomain(
      row,
      _sortedAnswers([for (final a in answerRows) _answerToDomain(a)]),
    );
  }

  /// Идентификатор другой (не удалённой) структурированной записи дня.
  Future<String?> _otherStructuredOn(String date, String exceptId) async {
    final row = await (_db.select(_db.journalEntries)
          ..where(
            (e) =>
                e.mode.equals(domain.JournalMode.structured.code) &
                e.entryDate.equals(date) &
                e.deletedAt.isNull() &
                e.id.equals(exceptId).not(),
          )
          ..limit(1))
        .getSingleOrNull();
    return row?.id;
  }

  @override
  Future<String> save(domain.JournalDraft draft) async {
    if (draft.isBlank) {
      throw ArgumentError('Пустую запись сохранять нельзя');
    }

    final id = draft.id ?? newId();
    final now = _nowMs();
    final date = draft.when.date.toIso();
    final entryAt = draft.when.toDateTime().toUtc().millisecondsSinceEpoch;
    final structured = draft.mode == domain.JournalMode.structured;

    await _db.transaction(() async {
      if (structured) {
        final other = await _otherStructuredOn(date, id);
        if (other != null) throw domain.StructuredEntryExistsException(other);
      }

      final existing = await (_db.select(_db.journalEntries)
            ..where((e) => e.id.equals(id)))
          .getSingleOrNull();

      final title = structured ? null : draft.title.trim();
      final body = structured ? null : draft.body;

      if (existing == null) {
        await _db.into(_db.journalEntries).insert(
              JournalEntriesCompanion.insert(
                id: id,
                mode: draft.mode.code,
                title: Value(title),
                body: Value(body),
                entryDate: date,
                entryAt: entryAt,
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        if (existing.mode != draft.mode.code) {
          throw ArgumentError('Вид записи менять нельзя');
        }
        await (_db.update(_db.journalEntries)..where((e) => e.id.equals(id)))
            .write(
          JournalEntriesCompanion(
            title: Value(title),
            body: Value(body),
            entryDate: Value(date),
            entryAt: Value(entryAt),
            updatedAt: Value(now),
          ),
        );
      }

      await (_db.delete(_db.journalAnswers)..where((a) => a.entryId.equals(id)))
          .go();
      if (structured) {
        for (final answer in draft.cleanAnswers) {
          await _db.into(_db.journalAnswers).insert(
                JournalAnswersCompanion.insert(
                  id: newId(),
                  entryId: id,
                  questionKey: answer.questionKey,
                  scaleValue: Value(answer.scale),
                  answerText: Value(answer.text),
                ),
              );
        }
      }
    });
    return id;
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(_db.journalEntries)..where((e) => e.id.equals(id)))
        .write(JournalEntriesCompanion(deletedAt: Value<int?>(_nowMs())));
  }

  @override
  Future<bool> restore(String id) async {
    return _db.transaction(() async {
      final row = await (_db.select(_db.journalEntries)
            ..where((e) => e.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return false;
      if (row.mode == domain.JournalMode.structured.code) {
        final other = await _otherStructuredOn(row.entryDate, id);
        if (other != null) return false;
      }
      await (_db.update(_db.journalEntries)..where((e) => e.id.equals(id)))
          .write(const JournalEntriesCompanion(deletedAt: Value<int?>(null)));
      return true;
    });
  }

  @override
  Future<int> purgeDeleted({required Duration olderThan}) async {
    final cutoff = _clock().toUtc().subtract(olderThan).millisecondsSinceEpoch;
    // Ответы удаляются каскадом (внешний ключ ON DELETE CASCADE).
    return (_db.delete(_db.journalEntries)
          ..where((e) => e.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}
