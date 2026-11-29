import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';

/// Вид записи: свободный текст или ответы на вопросы дня.
enum JournalMode {
  free,
  structured;

  /// Значение в базе данных.
  String get code => name;

  static JournalMode fromCode(String code) {
    return JournalMode.values.firstWhere(
      (mode) => mode.code == code,
      orElse: () => JournalMode.free,
    );
  }
}

/// Семь вопросов структурированной записи. [key] хранится в базе, поэтому
/// менять его нельзя: на него опирается и аналитика.
enum StructuredQuestion {
  feel('feel', isScale: true),
  energy('energy', isScale: true),
  planToday('plan_today'),
  news('news'),
  wentWell('went_well'),
  proudOf('proud_of'),
  improve('improve');

  const StructuredQuestion(this.key, {this.isScale = false});

  final String key;

  /// Вопрос с оценкой от 1 до 5 (и необязательным текстом).
  final bool isScale;

  static StructuredQuestion? fromKey(String key) {
    for (final question in StructuredQuestion.values) {
      if (question.key == key) return question;
    }
    return null;
  }
}

const int kScaleMin = 1;
const int kScaleMax = 5;

/// Ответ на один вопрос. Пустой ответ (нет оценки и нет текста) не хранится.
class JournalAnswer {
  const JournalAnswer({required this.questionKey, this.scale, this.text});

  final String questionKey;

  /// 1..5 или null.
  final int? scale;
  final String? text;

  bool get isBlank => scale == null && (text == null || text!.trim().isEmpty);

  @override
  bool operator ==(Object other) =>
      other is JournalAnswer &&
      other.questionKey == questionKey &&
      other.scale == scale &&
      other.text == text;

  @override
  int get hashCode => Object.hash(questionKey, scale, text);
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.mode,
    required this.title,
    required this.body,
    required this.when,
    required this.answers,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final JournalMode mode;
  final String title;
  final String body;

  /// Дата и время записи по часам пользователя.
  final WallTime when;
  final List<JournalAnswer> answers;
  final DateTime createdAt;
  final DateTime updatedAt;

  LocalDate get date => when.date;
  bool get isStructured => mode == JournalMode.structured;

  JournalAnswer? answerFor(StructuredQuestion question) {
    for (final answer in answers) {
      if (answer.questionKey == question.key) return answer;
    }
    return null;
  }

  /// Оценка настроения/энергии (1..5), если она есть.
  int? scaleFor(StructuredQuestion question) => answerFor(question)?.scale;
}

/// То, что пользователь вводит в редакторе.
class JournalDraft {
  const JournalDraft({
    required this.mode,
    required this.when,
    this.id,
    this.title = '',
    this.body = '',
    this.answers = const [],
  });

  /// null — запись ещё не сохранена.
  final String? id;
  final JournalMode mode;
  final WallTime when;
  final String title;
  final String body;
  final List<JournalAnswer> answers;

  /// Ответы без пустых и без повторов, оценка приведена к 1..5.
  List<JournalAnswer> get cleanAnswers {
    final seen = <String>{};
    final result = <JournalAnswer>[];
    for (final answer in answers) {
      final scale = answer.scale;
      final text = answer.text?.trim();
      final fixed = JournalAnswer(
        questionKey: answer.questionKey,
        scale: scale != null && scale >= kScaleMin && scale <= kScaleMax
            ? scale
            : null,
        text: text == null || text.isEmpty ? null : text,
      );
      if (fixed.isBlank) continue;
      if (StructuredQuestion.fromKey(fixed.questionKey) == null) continue;
      if (seen.add(fixed.questionKey)) result.add(fixed);
    }
    return result;
  }

  /// Пустую запись сохранять нельзя.
  bool get isBlank {
    return switch (mode) {
      JournalMode.free => title.trim().isEmpty && body.trim().isEmpty,
      JournalMode.structured => cleanAnswers.isEmpty,
    };
  }

  JournalDraft copyWith({
    WallTime? when,
    String? title,
    String? body,
    List<JournalAnswer>? answers,
  }) {
    return JournalDraft(
      id: id,
      mode: mode,
      when: when ?? this.when,
      title: title ?? this.title,
      body: body ?? this.body,
      answers: answers ?? this.answers,
    );
  }

  JournalDraft withId(String? value) {
    return JournalDraft(
      id: value,
      mode: mode,
      when: when,
      title: title,
      body: body,
      answers: answers,
    );
  }

  /// Для сравнения «есть ли несохранённые изменения».
  @override
  bool operator ==(Object other) {
    if (other is! JournalDraft) return false;
    if (other.id != id ||
        other.mode != mode ||
        other.when.compareTo(when) != 0 ||
        other.title != title ||
        other.body != body) {
      return false;
    }
    final a = cleanAnswers;
    final b = other.cleanAnswers;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(id, mode, when.toIso(), title, body);
}

/// На этот день уже есть структурированная запись (она может быть только одна).
class StructuredEntryExistsException implements Exception {
  const StructuredEntryExistsException(this.existingId);

  final String existingId;

  @override
  String toString() => 'StructuredEntryExistsException($existingId)';
}
