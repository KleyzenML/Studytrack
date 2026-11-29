/// Нижний регистр и «ё» → «е»: так сравниваем названия без учёта написания.
/// (SQLite сам не умеет игнорировать регистр кириллицы.)
String foldText(String text) => text.toLowerCase().replaceAll('ё', 'е');

/// Убирает лишние пробелы по краям и внутри, обрезает до [maxLength].
String normalizeName(String raw, {required int maxLength}) {
  final collapsed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (collapsed.length <= maxLength) return collapsed;
  return collapsed.substring(0, maxLength).trimRight();
}
