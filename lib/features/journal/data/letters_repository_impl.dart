import 'package:drift/drift.dart';

import 'package:studytrack/core/database/app_database.dart';
import 'package:studytrack/core/utils/uuid.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/features/journal/domain/letter.dart' as domain;
import 'package:studytrack/features/journal/domain/letters_repository.dart';

/// Номера уведомлений писем начинаются отсюда, чтобы не пересекаться
/// с напоминаниями (id * 32 + k) и с проверочным уведомлением (2 147 483 000).
const int kLetterNotificationBase = 2000000000;

class LettersRepositoryImpl implements LettersRepository {
  LettersRepositoryImpl(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static DateTime _fromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  domain.Letter _toDomain(SealedLetter row, {String? body}) {
    return domain.Letter(
      id: row.id,
      title: row.title ?? '',
      openAt: WallTime.parse(row.openLocal),
      notificationId: row.notificationId,
      openedAt: row.openedAt == null ? null : _fromMs(row.openedAt!),
      createdAt: _fromMs(row.createdAt),
      body: body,
    );
  }

  @override
  Stream<List<domain.Letter>> watchLetters() {
    // Колонку body не читаем вообще: текст не должен попадать в списки.
    final query = _db.selectOnly(_db.sealedLetters)
      ..addColumns([
        _db.sealedLetters.id,
        _db.sealedLetters.title,
        _db.sealedLetters.openLocal,
        _db.sealedLetters.notificationId,
        _db.sealedLetters.openedAt,
        _db.sealedLetters.createdAt,
      ]);
    return query.watch().map((rows) {
      final letters = [
        for (final row in rows)
          domain.Letter(
            id: row.read(_db.sealedLetters.id)!,
            title: row.read(_db.sealedLetters.title) ?? '',
            openAt: WallTime.parse(row.read(_db.sealedLetters.openLocal)!),
            notificationId: row.read(_db.sealedLetters.notificationId)!,
            openedAt: row.read(_db.sealedLetters.openedAt) == null
                ? null
                : _fromMs(row.read(_db.sealedLetters.openedAt)!),
            createdAt: _fromMs(row.read(_db.sealedLetters.createdAt)!),
          ),
      ]..sort((a, b) {
          final byOpen = a.openAt.compareTo(b.openAt);
          return byOpen != 0 ? byOpen : a.createdAt.compareTo(b.createdAt);
        });
      return letters;
    });
  }

  @override
  Future<String> create(domain.LetterDraft draft) async {
    if (draft.isBlank) throw ArgumentError('Пустое письмо отправлять нельзя');
    final now = _clock();
    if (!draft.openAt.toDateTime().isAfter(now)) {
      throw const domain.LetterOpenTimeException();
    }

    final id = newId();
    final nowMs = now.toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final maxExpr = _db.sealedLetters.notificationId.max();
      final maxRow = await (_db.selectOnly(_db.sealedLetters)
            ..addColumns([maxExpr]))
          .getSingle();
      final notificationId =
          (maxRow.read(maxExpr) ?? kLetterNotificationBase - 1) + 1;

      await _db.into(_db.sealedLetters).insert(
            SealedLettersCompanion.insert(
              id: id,
              title: Value(draft.title.trim().isEmpty ? null : draft.title.trim()),
              body: draft.body,
              openLocal: draft.openAt.toIso(),
              notificationId: notificationId,
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
    });
    return id;
  }

  @override
  Future<domain.Letter?> open(String id) async {
    final row = await (_db.select(_db.sealedLetters)
          ..where((l) => l.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;

    final now = _clock();
    final openAt = WallTime.parse(row.openLocal);
    // Время не пришло — текст не отдаём.
    if (openAt.toDateTime().isAfter(now)) return _toDomain(row);

    var current = row;
    if (row.openedAt == null) {
      final nowMs = now.toUtc().millisecondsSinceEpoch;
      await (_db.update(_db.sealedLetters)..where((l) => l.id.equals(id)))
          .write(
        SealedLettersCompanion(openedAt: Value(nowMs), updatedAt: Value(nowMs)),
      );
      current = row.copyWith(openedAt: Value(nowMs), updatedAt: nowMs);
    }
    return _toDomain(current, body: row.body);
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.sealedLetters)..where((l) => l.id.equals(id))).go();
  }
}
