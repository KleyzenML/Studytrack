import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';

String questionLabel(AppLocalizations l10n, StructuredQuestion question) {
  return switch (question) {
    StructuredQuestion.feel => l10n.journalQFeel,
    StructuredQuestion.energy => l10n.journalQEnergy,
    StructuredQuestion.planToday => l10n.journalQPlanToday,
    StructuredQuestion.news => l10n.journalQNews,
    StructuredQuestion.wentWell => l10n.journalQWentWell,
    StructuredQuestion.proudOf => l10n.journalQProud,
    StructuredQuestion.improve => l10n.journalQImprove,
  };
}

/// Подпись к краям шкалы 1..5. Для вопросов без шкалы — null.
({String low, String high})? scaleCaptions(
  AppLocalizations l10n,
  StructuredQuestion question,
) {
  return switch (question) {
    StructuredQuestion.feel => (
        low: l10n.journalScaleFeelLow,
        high: l10n.journalScaleFeelHigh,
      ),
    StructuredQuestion.energy => (
        low: l10n.journalScaleEnergyLow,
        high: l10n.journalScaleEnergyHigh,
      ),
    _ => null,
  };
}

/// Заголовок записи для списка: свой заголовок, иначе первая строка текста.
String entryHeadline(JournalEntry entry, AppLocalizations l10n) {
  if (entry.isStructured) return l10n.journalNewStructured;
  final title = entry.title.trim();
  if (title.isNotEmpty) return title;
  return _firstLine(entry.body);
}

/// Короткий фрагмент текста под заголовком.
String entryPreview(JournalEntry entry) {
  if (entry.isStructured) {
    // Первый ответ с текстом, по порядку вопросов.
    for (final answer in entry.answers) {
      final text = answer.text;
      if (text != null && text.trim().isNotEmpty) return text.trim();
    }
    return '';
  }
  if (entry.title.trim().isEmpty) {
    // Заголовка нет — первая строка уже показана как заголовок.
    final lines = entry.body.trim().split('\n');
    return lines.length > 1 ? lines.skip(1).join(' ').trim() : '';
  }
  return entry.body.trim().replaceAll('\n', ' ');
}

String _firstLine(String text) {
  final trimmed = text.trim();
  final index = trimmed.indexOf('\n');
  return index < 0 ? trimmed : trimmed.substring(0, index).trim();
}
