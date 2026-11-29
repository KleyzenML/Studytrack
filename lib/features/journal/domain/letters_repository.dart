import 'package:studytrack/features/journal/domain/letter.dart';

abstract class LettersRepository {
  /// Все письма (без текста). Сначала те, что откроются раньше.
  Stream<List<Letter>> watchLetters();

  /// Создаёт письмо. Пустой текст — ArgumentError, время не в будущем —
  /// [LetterOpenTimeException].
  Future<String> create(LetterDraft draft);

  /// Читает письмо. Пока время не пришло, текст не отдаётся (body == null).
  /// Первое прочтение запоминается. null — такого письма нет.
  Future<Letter?> open(String id);

  /// Удаляет письмо насовсем (для запечатанных — досрочно).
  Future<void> delete(String id);
}
