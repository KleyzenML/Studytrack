import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/domain/letters_repository.dart';
import 'package:studytrack/features/journal/presentation/letters_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Чтение письма. Пока время не пришло, показывает замок вместо текста.
class LetterReadScreen extends ConsumerStatefulWidget {
  const LetterReadScreen({required this.letterId, super.key});

  final String letterId;

  @override
  ConsumerState<LetterReadScreen> createState() => _LetterReadScreenState();
}

class _LetterReadScreenState extends ConsumerState<LetterReadScreen> {
  late final LettersRepository _repository;
  Letter? _letter;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(lettersRepositoryProvider);
    unawaited(_load());
  }

  Future<void> _load() async {
    Letter? letter;
    try {
      letter = await _repository.open(widget.letterId);
    } catch (_) {
      letter = null;
    }
    if (!mounted) return;
    setState(() {
      _letter = letter;
      _loaded = true;
    });
  }

  Future<void> _delete(bool sealed) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.letterDeleteTitle),
        content: Text(
          sealed ? l10n.letterDeleteBodySealed : l10n.letterDeleteBodyOpened,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('letter_delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _repository.delete(widget.letterId);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    router.pop();
    showMessageSnackBar(messenger, l10n.letterDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final letter = _letter;
    if (letter == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.mail_outline_rounded,
          title: l10n.letterNotFound,
          message: l10n.journalNotFoundMessage,
        ),
      );
    }

    final body = letter.body;
    final sealed = body == null;
    final title = letter.title.isEmpty ? l10n.letterUntitled : letter.title;

    final written = WallTime.fromDateTime(letter.createdAt.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: Text(sealed ? l10n.letterLockedTitle : title),
        actions: [
          IconButton(
            key: const Key('letter_delete_button'),
            tooltip: l10n.letterDeleteTooltip,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => unawaited(_delete(sealed)),
          ),
        ],
      ),
      body: sealed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(StSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 64,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: StSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: StSpacing.sm),
                    Text(
                      l10n.letterLockedBody(
                        formatWall(context, letter.openAt, today),
                      ),
                      key: const Key('letter_locked_text'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(StSpacing.screen),
              children: [
                Text(
                  l10n.letterWritten(formatWall(context, written, today)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: StSpacing.lg),
                SelectableText(
                  body,
                  key: const Key('letter_body_text'),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
    );
  }
}
