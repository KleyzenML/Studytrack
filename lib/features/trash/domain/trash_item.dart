/// Что можно найти в корзине. Письма себе сюда не попадают: они
/// удаляются сразу и насовсем, после подтверждения.
enum TrashKind { note, task, journal, goal, achievement }

/// Одна удалённая запись (без полного содержимого — только для списка).
class TrashItem {
  const TrashItem({
    required this.kind,
    required this.id,
    required this.title,
    required this.deletedAt,
  });

  final TrashKind kind;
  final String id;

  /// Название или начало текста. Может быть пустым — экран подставит
  /// «Без названия».
  final String title;
  final DateTime deletedAt;

  /// Один и тот же id может встретиться в разных таблицах, поэтому
  /// ключ включает вид записи.
  String get key => '${kind.name}:$id';

  /// Через сколько записи сотрутся сами: полных суток, округление вверх.
  /// Пока осталась хоть минута, это 1 день; после срока — 0.
  int daysLeft(DateTime now, Duration retention) {
    final left = deletedAt.add(retention).difference(now);
    if (left.isNegative || left == Duration.zero) return 0;
    return (left.inMinutes / (24 * 60)).ceil();
  }
}

/// Чем закончилась попытка восстановить запись.
enum RestoreResult {
  restored,

  /// Записи уже нет (например, её стёрла очистка).
  notFound,

  /// У дневника не может быть двух структурированных записей на один день.
  structuredDayTaken,

  /// Подзадачу нельзя вернуть без основной задачи.
  parentDeleted,
}

/// Сначала недавно удалённые; при равенстве — по виду и id, чтобы порядок
/// был стабильным.
List<TrashItem> sortTrash(Iterable<TrashItem> items) {
  final list = items.toList();
  list.sort((a, b) {
    final byTime = b.deletedAt.compareTo(a.deletedAt);
    if (byTime != 0) return byTime;
    final byKind = a.kind.index.compareTo(b.kind.index);
    if (byKind != 0) return byKind;
    return a.id.compareTo(b.id);
  });
  return list;
}

/// Заголовок для списка: название, а если его нет — первая непустая
/// строка текста (не длиннее [maxLength] символов).
String trashTitle(String? title, String? body, {int maxLength = 80}) {
  final t = (title ?? '').trim();
  if (t.isNotEmpty) return t;
  for (final line in (body ?? '').split('\n')) {
    final clean = line.trim();
    if (clean.isNotEmpty) {
      return clean.length <= maxLength
          ? clean
          : '${clean.substring(0, maxLength).trimRight()}…';
    }
  }
  return '';
}
