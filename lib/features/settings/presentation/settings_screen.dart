import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_card.dart';
import 'package:studytrack/core/widgets/st_section_header.dart';
import 'package:studytrack/features/settings/domain/app_preferences.dart';
import 'package:studytrack/features/settings/presentation/data_section.dart';
import 'package:studytrack/features/settings/presentation/settings_providers.dart';

/// Настройки: имя, язык, тема, данные и приватность. «О приложении» —
/// на этапе полировки.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preferences = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    final languages = <AppLanguage, String>{
      AppLanguage.system: l10n.languageSystem,
      AppLanguage.ru: l10n.languageRussian,
      AppLanguage.en: l10n.languageEnglish,
    };
    final themes = <AppThemeMode, String>{
      AppThemeMode.system: l10n.themeSystem,
      AppThemeMode.light: l10n.themeLight,
      AppThemeMode.dark: l10n.themeDark,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          StSpacing.screen,
          StSpacing.sm,
          StSpacing.screen,
          StSpacing.xxl,
        ),
        children: [
          StSectionHeader(l10n.settingsNameSection),
          StCard(
            child: _NameField(
              initial: preferences.userName,
              onSave: controller.setUserName,
            ),
          ),
          const SizedBox(height: StSpacing.xl),
          StSectionHeader(l10n.settingsLanguageSection),
          StCard(
            child: Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              children: [
                for (final entry in languages.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: preferences.language == entry.key,
                    onSelected: (_) => controller.setLanguage(entry.key),
                  ),
              ],
            ),
          ),
          const SizedBox(height: StSpacing.xl),
          StSectionHeader(l10n.settingsThemeSection),
          StCard(
            child: Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              children: [
                for (final entry in themes.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: preferences.themeMode == entry.key,
                    onSelected: (_) => controller.setThemeMode(entry.key),
                  ),
              ],
            ),
          ),
          const SizedBox(height: StSpacing.xl),
          StSectionHeader(l10n.settingsDataSection),
          const DataSection(),
        ],
      ),
    );
  }
}

/// Поле имени для приветствия. Сохраняется по «Готово», при уходе из поля
/// и при закрытии экрана — без записи на каждую букву.
class _NameField extends StatefulWidget {
  const _NameField({required this.initial, required this.onSave});

  final String initial;
  final Future<void> Function(String name) onSave;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final TextEditingController _controller;
  late String _saved;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
    _saved = widget.initial.trim();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text == _saved) return;
    _saved = text;
    unawaited(widget.onSave(text).catchError((Object _) {}));
  }

  @override
  void dispose() {
    final text = _controller.text.trim();
    if (text != _saved) {
      // Обновление настроек во время удаления виджетов не допускается —
      // откладываем на следующий такт.
      final save = widget.onSave;
      Future<void>.microtask(() => save(text).catchError((Object _) {}));
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Focus(
      onFocusChange: (hasFocus) {
        if (!hasFocus) _save();
      },
      child: TextField(
        key: const Key('settings_name_field'),
        controller: _controller,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: l10n.settingsNameHint,
          helperText: l10n.settingsNameHelp,
        ),
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
