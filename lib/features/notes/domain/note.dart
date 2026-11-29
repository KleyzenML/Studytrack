// Доменный слой: чистый Dart, без Flutter и без базы данных.

const int kMaxTagLength = 30;
const int kMaxCategoryNameLength = 40;

/// Приводит текст к виду для поиска: нижний регистр, «ё» считается «е».
/// SQLite сам не умеет игнорировать регистр кириллицы, поэтому ищем в Dart.
String foldForSearch(String text) => text.toLowerCase().replaceAll('ё', 'е');

String _collapse(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Тег: без «#», в нижнем регистре, пробелы схлопнуты, длина ограничена.
/// Пустая строка означает «тега нет».
String normalizeTagName(String raw) {
  var text = raw.trim();
  while (text.startsWith('#')) {
    text = text.substring(1).trimLeft();
  }
  text = _collapse(text).toLowerCase();
  if (text.length > kMaxTagLength) {
    text = text.substring(0, kMaxTagLength).trimRight();
  }
  return text;
}

/// Название категории: пробелы схлопнуты, длина ограничена.
String normalizeCategoryName(String raw) {
  var text = _collapse(raw);
  if (text.length > kMaxCategoryNameLength) {
    text = text.substring(0, kMaxCategoryNameLength).trimRight();
  }
  return text;
}

class NoteTag {
  const NoteTag({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is NoteTag && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

class NoteCategory {
  const NoteCategory({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is NoteCategory && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Сохранённая заметка. Моменты времени — в UTC.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    required this.isPinned,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String? categoryId;
  final bool isPinned;
  final List<NoteTag> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Заголовок для списка: название заметки или, если его нет,
  /// первая непустая строка текста. Пустая строка — совсем пустая заметка.
  String get headline {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) return trimmed;
    for (final line in content.split('\n')) {
      if (line.trim().isNotEmpty) return line.trim();
    }
    return '';
  }

  /// Короткий фрагмент текста под заголовком (без самого заголовка).
  String get snippet {
    if (title.trim().isNotEmpty) return _collapse(content);
    final lines = content.split('\n');
    final first = lines.indexWhere((line) => line.trim().isNotEmpty);
    if (first < 0) return '';
    return _collapse(lines.skip(first + 1).join('\n'));
  }
}

/// То, что пользователь ввёл в редакторе. Если [id] не задан — это новая
/// заметка.
class NoteDraft {
  const NoteDraft({
    this.id,
    this.title = '',
    this.content = '',
    this.categoryId,
    this.isPinned = false,
    this.tagNames = const [],
  });

  final String? id;
  final String title;
  final String content;
  final String? categoryId;
  final bool isPinned;
  final List<String> tagNames;

  /// Пустая заметка (ни заголовка, ни текста) не сохраняется.
  bool get isBlank => title.trim().isEmpty && content.trim().isEmpty;

  NoteDraft withId(String? newId) {
    return NoteDraft(
      id: newId,
      title: title,
      content: content,
      categoryId: categoryId,
      isPinned: isPinned,
      tagNames: tagNames,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is! NoteDraft) return false;
    if (other.tagNames.length != tagNames.length) return false;
    for (var i = 0; i < tagNames.length; i++) {
      if (other.tagNames[i] != tagNames[i]) return false;
    }
    return other.id == id &&
        other.title == title &&
        other.content == content &&
        other.categoryId == categoryId &&
        other.isPinned == isPinned;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, content, categoryId, isPinned, Object.hashAll(tagNames));
}
