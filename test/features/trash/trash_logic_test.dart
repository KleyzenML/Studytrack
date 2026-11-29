import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/constants/retention.dart';
import 'package:studytrack/features/trash/domain/trash_item.dart';

TrashItem item(
  String id,
  DateTime deletedAt, {
  TrashKind kind = TrashKind.note,
}) =>
    TrashItem(kind: kind, id: id, title: 't$id', deletedAt: deletedAt);

void main() {
  group('daysLeft', () {
    final deleted = DateTime.utc(2026, 11, 1, 12);

    test('сразу после удаления — все 30 дней', () {
      expect(item('a', deleted).daysLeft(deleted, kDeletedRetention), 30);
    });

    test('неполные сутки округляются вверх', () {
      final now = deleted.add(const Duration(days: 29, hours: 1));
      expect(item('a', deleted).daysLeft(now, kDeletedRetention), 1);
    });

    test('ровно через 10 суток осталось 20', () {
      final now = deleted.add(const Duration(days: 10));
      expect(item('a', deleted).daysLeft(now, kDeletedRetention), 20);
    });

    test('после срока — 0', () {
      final now = deleted.add(const Duration(days: 31));
      expect(item('a', deleted).daysLeft(now, kDeletedRetention), 0);
      final exact = deleted.add(kDeletedRetention);
      expect(item('a', deleted).daysLeft(exact, kDeletedRetention), 0);
    });
  });

  test('sortTrash: недавние первыми, ничья — по виду и id', () {
    final t = DateTime.utc(2026, 11, 1);
    final sorted = sortTrash([
      item('old', t),
      item('new', t.add(const Duration(days: 1))),
      item('b', t.add(const Duration(hours: 1)), kind: TrashKind.task),
      item('a', t.add(const Duration(hours: 1)), kind: TrashKind.task),
      item('n', t.add(const Duration(hours: 1))),
    ]);
    expect([for (final i in sorted) i.id], ['new', 'n', 'a', 'b', 'old']);
  });

  test('key включает вид записи', () {
    final t = DateTime.utc(2026, 11, 1);
    expect(item('1', t).key, isNot(item('1', t, kind: TrashKind.task).key));
  });

  group('trashTitle', () {
    test('берёт название', () {
      expect(trashTitle('  Идея ', 'текст'), 'Идея');
    });
    test('без названия — первая непустая строка', () {
      expect(trashTitle('', '\n  \nПервая\nВторая'), 'Первая');
      expect(trashTitle(null, 'Текст'), 'Текст');
    });
    test('длинную строку обрезает', () {
      final long = 'а' * 200;
      final result = trashTitle('', long);
      expect(result.length, 81);
      expect(result.endsWith('…'), isTrue);
    });
    test('пусто — пустая строка', () {
      expect(trashTitle(null, null), '');
      expect(trashTitle(' ', ' \n '), '');
    });
  });
}
