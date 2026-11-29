import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_error_state.dart';
import 'package:studytrack/features/journal/domain/letter.dart';
import 'package:studytrack/features/journal/presentation/letters_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Список писем: ждут открытия, можно прочитать, прочитанные.
class LettersScreen extends ConsumerStatefulWidget {
  const LettersScreen({super.key});

  @override
  ConsumerState<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends ConsumerState<LettersScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Пока приложение было свёрнуто, время некоторых писем могло прийти.
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final letters = ref.watch(allLettersProvider);
    final now = ref.watch(letterClockProvider)();
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuLetters)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('letters_write_button'),
        heroTag: null,
        onPressed: () => unawaited(context.push(AppRoutes.letterNew)),
        icon: const Icon(Icons.edit_rounded),
        label: Text(l10n.lettersWrite),
      ),
      body: letters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => StErrorState(
          message: l10n.lettersLoadError,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(allLettersProvider),
        ),
        data: (all) {
          if (all.isEmpty) {
            return StEmptyState(
              icon: Icons.mail_outline_rounded,
              title: l10n.lettersEmptyTitle,
              message: l10n.lettersEmptyMessage,
            );
          }

          final byState = <LetterState, List<Letter>>{
            for (final state in LetterState.values) state: [],
          };
          for (final letter in all) {
            byState[letter.stateAt(now)]!.add(letter);
          }
          // Прочитанные — сначала недавние.
          byState[LetterState.read]!
              .sort((a, b) => b.openedAt!.compareTo(a.openedAt!));

          Widget section(String title, List<Letter> items) {
            if (items.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: StSpacing.lg,
                    bottom: StSpacing.sm,
                  ),
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
                for (final letter in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: StSpacing.sm),
                    child: _LetterTile(
                      letter: letter,
                      state: letter.stateAt(now),
                      today: today,
                    ),
                  ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              StSpacing.screen,
              0,
              StSpacing.screen,
              96,
            ),
            children: [
              section(l10n.lettersSectionReady, byState[LetterState.ready]!),
              section(l10n.lettersSectionSealed, byState[LetterState.sealed]!),
              section(l10n.lettersSectionRead, byState[LetterState.read]!),
            ],
          );
        },
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.state,
    required this.today,
  });

  final Letter letter;
  final LetterState state;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final icon = switch (state) {
      LetterState.sealed => Icons.lock_outline_rounded,
      LetterState.ready => Icons.mark_email_unread_outlined,
      LetterState.read => Icons.drafts_outlined,
    };
    final subtitle = switch (state) {
      LetterState.sealed =>
        l10n.letterOpensAt(formatWall(context, letter.openAt, today)),
      LetterState.ready => l10n.letterReadyHint,
      LetterState.read => l10n.letterWasRead,
    };
    final title = letter.title.isEmpty ? l10n.letterUntitled : letter.title;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('letter_tile_${letter.id}'),
        onTap: () => unawaited(context.push(AppRoutes.letter(letter.id))),
        child: Padding(
          padding: const EdgeInsets.all(StSpacing.lg),
          child: Row(
            children: [
              Icon(
                icon,
                color: state == LetterState.ready
                    ? scheme.primary
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: StSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: StSpacing.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
