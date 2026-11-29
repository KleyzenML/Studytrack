import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/widgets/st_empty_state.dart';
import 'package:studytrack/core/widgets/st_snackbar.dart';
import 'package:studytrack/features/notes/domain/note.dart';
import 'package:studytrack/features/notes/domain/notes_repository.dart';
import 'package:studytrack/features/notes/presentation/category_sheet.dart';
import 'package:studytrack/features/notes/presentation/notes_providers.dart';

/// Редактор заметки. Кнопки «Сохранить» нет: текст сохраняется сам —
/// через 0,7 с после последнего нажатия, при сворачивании приложения и
/// при выходе с экрана. Пустая заметка не сохраняется.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({this.noteId, super.key});

  /// null — создаём новую заметку.
  final String? noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen>
    with WidgetsBindingObserver {
  static const _autosaveDelay = Duration(milliseconds: 700);

  // Репозиторий берём один раз: после закрытия экрана ref использовать нельзя,
  // а сохранение при выходе выполняется уже после закрытия.
  late final NotesRepository _repository;

  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();
  final _contentFocus = FocusNode();
  final _tags = <String>[];

  String? _id;
  String? _categoryId;
  bool _isPinned = false;

  bool _loaded = false;
  bool _notFound = false;
  bool _deleted = false;

  /// Последнее, что реально записано в базу. Сравниваем с ним, чтобы не
  /// сохранять одно и то же.
  NoteDraft? _lastSaved;

  Timer? _debounce;

  /// Очередь сохранений: следующее начинается, когда закончилось прошлое.
  /// Иначе два быстрых сохранения новой заметки создали бы два дубликата.
  Future<void> _saveQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _repository = ref.read(notesRepositoryProvider);
    _id = widget.noteId;
    WidgetsBinding.instance.addObserver(this);
    if (_id == null) {
      _loaded = true;
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    Note? note;
    try {
      note = await _repository.getNote(_id!);
    } catch (_) {
      note = null;
    }
    if (!mounted) return;

    if (note == null) {
      setState(() => _notFound = true);
      return;
    }
    final loadedNote = note;
    setState(() {
      _titleController.text = loadedNote.title;
      _contentController.text = loadedNote.content;
      _categoryId = loadedNote.categoryId;
      _isPinned = loadedNote.isPinned;
      _tags
        ..clear()
        ..addAll(loadedNote.tags.map((tag) => tag.name));
      _loaded = true;
      _lastSaved = _buildDraft();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    // Последнее сохранение при выходе с экрана.
    if (_loaded && !_deleted) {
      _enqueueSave(_buildDraft());
    }
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Приложение уходит в фон — система может его завершить, поэтому
    // сохраняем немедленно.
    if (state != AppLifecycleState.resumed && _loaded && !_deleted) {
      _debounce?.cancel();
      _enqueueSave(_buildDraft());
    }
  }

  NoteDraft _buildDraft() {
    // Тег, который начали вводить, но не подтвердили, тоже не теряем.
    final tags = [..._tags];
    final pending = normalizeTagName(_tagController.text);
    if (pending.isNotEmpty && !tags.contains(pending)) tags.add(pending);

    return NoteDraft(
      id: _id,
      title: _titleController.text,
      content: _contentController.text,
      categoryId: _categoryId,
      isPinned: _isPinned,
      tagNames: tags,
    );
  }

  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(_autosaveDelay, () => _enqueueSave(_buildDraft()));
  }

  void _enqueueSave(NoteDraft draft) {
    _saveQueue = _saveQueue.then((_) => _performSave(draft));
  }

  Future<void> _performSave(NoteDraft draft) async {
    if (_deleted) return;

    // Идентификатор подставляем в момент сохранения: к этому времени
    // предыдущее сохранение могло уже создать заметку.
    final toSave = draft.withId(_id);
    if (toSave.isBlank || toSave == _lastSaved) return;

    try {
      final id = await _repository.save(toSave);
      _id = id;
      _lastSaved = toSave.withId(id);
      if (mounted) setState(() {}); // появилась кнопка «Удалить»
    } catch (error) {
      // Содержимое заметки в журнал не пишем — только тип ошибки.
      debugPrint('Сохранение заметки не удалось: ${error.runtimeType}');
      if (mounted) {
        showMessageSnackBar(
          ScaffoldMessenger.of(context),
          AppLocalizations.of(context).noteSaveError,
        );
      }
    }
  }

  Future<void> _pickCategory() async {
    final choice = await showCategorySheet(
      context,
      selectable: true,
      selectedId: _categoryId,
    );
    if (choice == null || !mounted) return;
    setState(() => _categoryId = choice.id);
    _onChanged();
  }

  void _addTagsFrom(String raw) {
    var changed = false;
    for (final part in raw.split(RegExp(r'[,\n]'))) {
      final name = normalizeTagName(part);
      if (name.isNotEmpty && !_tags.contains(name)) {
        _tags.add(name);
        changed = true;
      }
    }
    if (changed) {
      setState(() {});
      _onChanged();
    }
  }

  void _removeTag(String name) {
    setState(() => _tags.remove(name));
    _onChanged();
  }

  void _togglePin() {
    setState(() => _isPinned = !_isPinned);
    _onChanged();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    _debounce?.cancel();
    _deleted = true; // больше ничего не сохраняем

    // Дожидаемся уже начатых сохранений, чтобы удаление было последним.
    await _saveQueue;
    final id = _id;
    if (id != null) {
      try {
        await _repository.softDelete(id);
      } catch (_) {
        _deleted = false;
        showMessageSnackBar(messenger, l10n.genericError);
        return;
      }
      final repository = _repository;
      showUndoSnackBar(
        messenger,
        message: l10n.noteDeleted,
        actionLabel: l10n.actionUndo,
        onUndo: () => unawaited(repository.restore(id)),
      );
    }
    if (mounted) router.pop();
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
          title: l10n.noteNotFound,
          message: l10n.noteNotFoundMessage,
        ),
      );
    }
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final categories =
        ref.watch(noteCategoriesProvider).value ?? const <NoteCategory>[];
    String? categoryName;
    for (final category in categories) {
      if (category.id == _categoryId) categoryName = category.name;
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: _isPinned ? l10n.noteUnpin : l10n.notePin,
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            ),
            onPressed: _togglePin,
          ),
          if (_id != null)
            IconButton(
              tooltip: l10n.noteDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => unawaited(_delete()),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StSpacing.screen),
            child: TextField(
              key: const Key('note_title_field'),
              controller: _titleController,
              onChanged: (_) => _onChanged(),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              // «Далее» ведёт сразу в текст, а не в поле тегов.
              onSubmitted: (_) => _contentFocus.requestFocus(),
              style: theme.textTheme.headlineMedium,
              decoration: InputDecoration(
                hintText: l10n.noteTitleHint,
                border: InputBorder.none,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StSpacing.screen),
            child: Wrap(
              spacing: StSpacing.sm,
              runSpacing: StSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.folder_outlined, size: 18),
                  label: Text(categoryName ?? l10n.noteCategoryNone),
                  onPressed: () => unawaited(_pickCategory()),
                ),
                for (final tag in _tags)
                  InputChip(
                    label: Text('#$tag'),
                    onDeleted: () => _removeTag(tag),
                  ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    key: const Key('note_tag_field'),
                    controller: _tagController,
                    textInputAction: TextInputAction.done,
                    onChanged: (value) {
                      if (value.contains(',')) {
                        _addTagsFrom(value);
                        _tagController.clear();
                      }
                    },
                    onSubmitted: (value) {
                      _addTagsFrom(value);
                      _tagController.clear();
                    },
                    decoration: InputDecoration(
                      hintText: l10n.noteTagHint,
                      isDense: true,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: StSpacing.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: StSpacing.screen),
              child: TextField(
                key: const Key('note_content_field'),
                controller: _contentController,
                focusNode: _contentFocus,
                // Новая заметка: сразу можно писать, клавиатура открыта.
                autofocus: widget.noteId == null,
                onChanged: (_) => _onChanged(),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: l10n.noteContentHint,
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
