import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/core/notifications/notice_source.dart';
import 'package:studytrack/features/journal/application/letter_notice_source.dart';
import 'package:studytrack/features/journal/presentation/letters_providers.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';

/// Источник уведомлений «Письма себе». Тексты — на языке интерфейса
/// (при «как в системе» — на языке телефона). Содержимого письма в них нет.
final letterNoticeSourceProvider = Provider<LetterNoticeSource>((ref) {
  return LetterNoticeSource(
    repository: ref.watch(lettersRepositoryProvider),
    texts: () {
      final language = ref.read(settingsControllerProvider).language;
      final locale = switch (language) {
        AppLanguage.ru => const Locale('ru'),
        AppLanguage.en => const Locale('en'),
        AppLanguage.system => PlatformDispatcher.instance.locale,
      };
      final supported = AppLocalizations.supportedLocales.any(
        (l) => l.languageCode == locale.languageCode,
      );
      final l10n = lookupAppLocalizations(
        supported ? Locale(locale.languageCode) : const Locale('en'),
      );
      return (title: l10n.letterNoticeTitle, body: l10n.letterNoticeBody);
    },
  );
});

/// Все дополнительные источники уведомлений приложения. Подключается
/// в main через overrideWith.
final appNoticeSourcesProvider = Provider<List<NoticeSource>>((ref) {
  return [ref.watch(letterNoticeSourceProvider)];
});
