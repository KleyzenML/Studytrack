import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/core/utils/wall_time.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_repository.dart';
import 'package:studytrack/features/journal/presentation/journal_formatting.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Редактор записи: свободной или «Итоги дня». Явная кнопка «Сохранить» и
/// вопрос при выходе с несохранёнными изменениями.
class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({
    this.entryId,
    this.mode = JournalMode.free,
    this.initialDate,
    super.key,
  });

  /// null — новая запись.
  final String? entryId;

  /// Вид новой записи (у существующей берётся из базы).
  final JournalMode mode;
  final LocalDate? initialDate;

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  late final JournalRepository _repository;

  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _answerControllers = {
    for (final q in StructuredQuestion.values) q: TextEditingController(),
  };
  final _scales = <StructuredQuestion, int?>{};

  late JournalMode _mode;
  String? _id;
  late WallTime _when;
  bool _loaded = false;
  bool _notFound = false;
  bool _saving = false;
  JournalDraft? _initial;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(journalRepositoryProvider);
    _mode = widget.mode;
    _id = widget.entryId;

    final now = DateTime.now();
    final today = ref.read(todayProvider);
    _when = WallTime(
      widget.initialDate ?? today,
      now.hour * 60 + now.minute,
    );

    if (_id == null) {
      _loaded = true;
      _initial = _draft();
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    JournalEntry? entry;
    try {
      entry = await _repository.getEntry(_id!);
    } catch (_) {
      entry = null;
    }
    if (!mounted) return;
    if (entry == null) {
      setState(() => _notFound = true);
      return;
    }
    final loaded = entry;
    setState(() {
      _mode = loaded.mode;
      _when = loaded.when;
      _titleController.text = loaded.title;
      _bodyController.text = loaded.body;
      for (final answer in loaded.answers) {
        final question = StructuredQuestion.fromKey(answer.questionKey);
        if (question == null) continue;
        _scales[question] = answer.scale;
        _answerControllers[question]!.text = answer.text ?? '';
      }
      _loaded = true;
      _initial = _draft();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    for (final controller in _answerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  JournalDraft _draft() {
    final structured = _mode == JournalMode.structured;
    return JournalDraft(
      id: _id,
      mode: _mode,
      when: _when,
      title: structured ? '' : _titleController.text,
      body: structured ? '' : _bodyController.text,
      answers: structured
          ? [
              for (final q in StructuredQuestion.values)
                JournalAnswer(
                  questionKey: q.key,
                  scale: _scales[q],
                  text: _answerControllers[q]!.text,
                ),
            ]
          : const [],
    );
  }

  bool get _dirty => _loaded && _initial != null && _draft() != _initial;

  Future<bool> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.taskDiscardTitle),
        content: Text(l10n.taskDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.taskKeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.taskDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final draft = _draft();
    if (draft.isBlank) return;

    setState(() => _saving = true);
    try {
      await _repository.save(draft);
    } on StructuredEntryExistsException {
      if (mounted) setState(() => _saving = false);
      showMessageSnackBar(messenger, l10n.journalStructuredExists);
      return;
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    if (!mounted) return;
    setState(() {
      _initial = draft;
      _saving = false;
    });
    router.pop();
  }

  Future<void> _delete() async {
    final id = _id;
    if (id == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await _repository.softDelete(id);
    } catch (_) {
      showMessageSnackBar(messenger, l10n.genericError);
      return;
    }
    final repository = _repository;
    showUndoSnackBar(
      messenger,
      message: l10n.journalEntryDeleted,
      actionLabel: l10n.actionUndo,
      onUndo: () => unawaited(_undo(repository, id, messenger, l10n)),
    );
    if (mounted) {
      setState(() => _initial = _draft()); // без вопроса о несохранённом
      router.pop();
    }
  }

  static Future<void> _undo(
    JournalRepository repository,
    String id,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    final ok = await repository.restore(id);
    if (!ok) showMessageSnackBar(messenger, l10n.journalRestoreBlocked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _when.date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _when = _when.withDate(LocalDate.fromDateTime(picked)));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _when.hour, minute: _when.minute),
    );
    if (picked == null) return;
    setState(
      () => _when = WallTime(_when.date, picked.hour * 60 + picked.minute),
    );
  }

  Widget _whenRow(AppLocalizations l10n, LocalDate today) {
    return Row(
      children: [
        ActionChip(
          key: const Key('journal_date_row'),
          avatar: const Icon(Icons.calendar_today_rounded, size: 18),
          label: Text(formatDueDate(context, _when.date, today)),
          onPressed: () => unawaited(_pickDate()),
        ),
        const SizedBox(width: StSpacing.sm),
        ActionChip(
          key: const Key('journal_time_row'),
          avatar: const Icon(Icons.schedule_rounded, size: 18),
          label: Text(formatMinutes(context, _when.minutes)),
          onPressed: () => unawaited(_pickTime()),
        ),
      ],
    );
  }

  Widget _freeBody(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('journal_title_field'),
          controller: _titleController,
          onChanged: (_) => setState(() {}),
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          style: theme.textTheme.headlineMedium,
          decoration: InputDecoration(
            hintText: l10n.journalTitleHint,
            border: InputBorder.none,
          ),
        ),
        Expanded(
          child: TextField(
            key: const Key('journal_body_field'),
            controller: _bodyController,
            autofocus: widget.entryId == null,
            onChanged: (_) => setState(() {}),
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: l10n.journalBodyHint,
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _question(
    AppLocalizations l10n,
    ThemeData theme,
    StructuredQuestion question,
  ) {
    final captions = scaleCaptions(l10n, question);
    return Padding(
      padding: const EdgeInsets.only(bottom: StSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            questionLabel(l10n, question),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: StSpacing.sm),
          if (question.isScale) ...[
            Wrap(
              spacing: StSpacing.sm,
              children: [
                for (var n = kScaleMin; n <= kScaleMax; n++)
                  ChoiceChip(
                    key: Key('journal_scale_${question.key}_$n'),
                    label: Text('$n'),
                    selected: _scales[question] == n,
                    // Повторное нажатие снимает оценку (вопрос пропущен).
                    onSelected: (on) => setState(
                      () => _scales[question] = on ? n : null,
                    ),
                  ),
              ],
            ),
            if (captions != null)
              Padding(
                padding: const EdgeInsets.only(top: StSpacing.xs),
                child: Text(
                  '1 — ${captions.low} · 5 — ${captions.high}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: StSpacing.sm),
          ],
          TextField(
            key: Key('journal_answer_${question.key}'),
            controller: _answerControllers[question],
            onChanged: (_) => setState(() {}),
            minLines: question.isScale ? 1 : 2,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: question.isScale
                  ? l10n.journalScaleNoteHint
                  : l10n.journalAnswerHint,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (_notFound) {
      return Scaffold(
        appBar: AppBar(),
        body: StEmptyState(
          icon: Icons.search_off_rounded,
          title: l10n.journalNotFound,
          message: l10n.journalNotFoundMessage,
        ),
      );
    }
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final today = ref.watch(todayProvider);
    final isNew = _id == null;
    final structured = _mode == JournalMode.structured;
    final canSave = !_draft().isBlank && !_saving;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        final discard = await _confirmDiscard();
        if (discard && mounted) {
          setState(() => _initial = _draft());
          router.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNew
                ? (structured
                    ? l10n.journalEditorNewStructured
                    : l10n.journalEditorNewFree)
                : l10n.journalEditorEdit,
          ),
          actions: [
            if (!isNew)
              IconButton(
                key: const Key('journal_delete_button'),
                tooltip: l10n.journalDeleteTooltip,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => unawaited(_delete()),
              ),
            TextButton(
              key: const Key('journal_save_button'),
              onPressed: canSave ? () => unawaited(_save()) : null,
              child: Text(l10n.actionSave),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StSpacing.screen),
          child: structured
              ? ListView(
                  padding: const EdgeInsets.only(bottom: StSpacing.xxl),
                  children: [
                    _whenRow(l10n, today),
                    const SizedBox(height: StSpacing.md),
                    Text(
                      l10n.journalStructuredIntro,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: StSpacing.xl),
                    for (final q in StructuredQuestion.values)
                      _question(l10n, theme, q),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _whenRow(l10n, today),
                    const SizedBox(height: StSpacing.sm),
                    Expanded(child: _freeBody(l10n, theme)),
                  ],
                ),
        ),
      ),
    );
  }
}
