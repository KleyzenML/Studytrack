import 'package:studytrack/core/utils/wall_time.dart';

/// Состояние письма относительно «сейчас».
enum LetterState {
  /// Время открытия ещё не пришло.
  sealed,

  /// Время пришло, но письмо ещё не читали.
  ready,

  /// Письмо уже прочитано.
  read,
}

class Letter {
  const Letter({
    required this.id,
    required this.title,
    required this.openAt,
    required this.notificationId,
    required this.openedAt,
    required this.createdAt,
    this.body,
  });

  final String id;
  final String title;

  /// Когда письмо открывается (по часам пользователя).
  final WallTime openAt;
  final int notificationId;
  final DateTime? openedAt;
  final DateTime createdAt;

  /// Текст. В списках всегда null; приходит только из `open`, и только когда
  /// время пришло.
  final String? body;

  LetterState stateAt(DateTime now) {
    if (openedAt != null) return LetterState.read;
    return openAt.toDateTime().isAfter(now)
        ? LetterState.sealed
        : LetterState.ready;
  }
}

/// Новое письмо.
class LetterDraft {
  const LetterDraft({
    required this.body,
    required this.openAt,
    this.title = '',
  });

  final String title;
  final String body;
  final WallTime openAt;

  bool get isBlank => body.trim().isEmpty;
}

/// Время открытия должно быть в будущем.
class LetterOpenTimeException implements Exception {
  const LetterOpenTimeException();

  @override
  String toString() => 'LetterOpenTimeException';
}
