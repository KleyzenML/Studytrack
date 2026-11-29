import 'package:studytrack/core/notifications/notice_source.dart';
import 'package:studytrack/core/notifications/notification_scheduler.dart';
import 'package:studytrack/features/journal/domain/letters_repository.dart';

/// Тексты уведомления. В них нет содержимого письма.
typedef LetterNoticeTexts = ({String title, String body});

/// Для каждого непрочитанного письма — одно уведомление в момент открытия.
class LetterNoticeSource implements NoticeSource {
  LetterNoticeSource({
    required LettersRepository repository,
    required LetterNoticeTexts Function() texts,
  })  : _repository = repository, // ignore: prefer_initializing_formals
        _texts = texts; // ignore: prefer_initializing_formals

  final LettersRepository _repository;
  final LetterNoticeTexts Function() _texts;

  @override
  Stream<List<ScheduledNotice>> watchNotices() {
    return _repository.watchLetters().map((letters) {
      final texts = _texts();
      return [
        for (final letter in letters)
          if (letter.openedAt == null)
            ScheduledNotice(
              id: letter.notificationId,
              title: texts.title,
              body: texts.body,
              when: letter.openAt.toDateTime(),
              payload: 'letter:${letter.id}',
            ),
      ];
    });
  }
}
