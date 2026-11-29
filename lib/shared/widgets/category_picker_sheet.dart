import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/text_utils.dart';
import 'package:studytrack/shared/models/category_item.dart';

/// Что можно делать с категориями модуля. У каждого модуля свой список,
/// поэтому лист получает действия снаружи и сам ничего не знает о базе.
class CategoryActions {
  const CategoryActions({
    required this.source,
    required this.create,
    required this.rename,
    required this.delete,
    required this.deleteBody,
    this.maxNameLength = 40,
  });

  /// Провайдер со списком категорий.
  final StreamProvider<List<CategoryItem>> source;
  final Future<CategoryItem> Function(String name) create;
  final Future<bool> Function(String id, String name) rename;
  final Future<void> Function(String id) delete;

  /// Текст предупреждения при удалении (зависит от модуля).
  final String Function(AppLocalizations l10n, String name) deleteBody;
  final int maxNameLength;
}

/// Результат выбора. Отдельный класс нужен, чтобы отличить «выбрали
/// „без категории“» (id == null) от «закрыли лист» (результата нет).
class CategoryChoice {
  const CategoryChoice(this.id);

  final String? id;
}

/// [selectable] == true: нажатие выбирает категорию (редактор).
/// [selectable] == false: режим управления — переименование и удаление.
Future<CategoryChoice?> showCategoryPicker(
  BuildContext context, {
  required CategoryActions actions,
  required bool selectable,
  String? selectedId,
}) {
  return showModalBottomSheet<CategoryChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CategoryPickerSheet(
      actions: actions,
      selectable: selectable,
      selectedId: selectedId,
    ),
  );
}

class CategoryPickerSheet extends ConsumerStatefulWidget {
  const CategoryPickerSheet({
    required this.actions,
    required this.selectable,
    this.selectedId,
    super.key,
  });

  final CategoryActions actions;
  final bool selectable;
  final String? selectedId;

  @override
  ConsumerState<CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<CategoryPickerSheet> {
  final _newController = TextEditingController();

  CategoryActions get _actions => widget.actions;

  @override
  void dispose() {
    _newController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _newController.text;
    if (normalizeName(name, maxLength: _actions.maxNameLength).isEmpty) return;

    final created = await _actions.create(name);
    if (!mounted) return;

    if (widget.selectable) {
      Navigator.of(context).pop(CategoryChoice(created.id));
    } else {
      _newController.clear();
    }
  }

  Future<void> _rename(CategoryItem category) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(
        initial: category.name,
        maxLength: _actions.maxNameLength,
      ),
    );
    if (newName == null) return;
    await _actions.rename(category.id, newName);
  }

  Future<void> _confirmDelete(CategoryItem category) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.categoryDeleteTitle),
        content: Text(_actions.deleteBody(l10n, category.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _actions.delete(category.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final categories =
        ref.watch(_actions.source).value ?? const <CategoryItem>[];

    return Padding(
      // Поднимаем лист над клавиатурой.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.screen,
                0,
                StSpacing.screen,
                StSpacing.sm,
              ),
              child: Text(
                l10n.categorySheetTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: StSpacing.sm),
                children: [
                  if (widget.selectable)
                    ListTile(
                      leading: Icon(
                        widget.selectedId == null
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                      ),
                      title: Text(l10n.categoryNone),
                      onTap: () =>
                          Navigator.of(context).pop(const CategoryChoice(null)),
                    ),
                  for (final category in categories)
                    ListTile(
                      leading: widget.selectable
                          ? Icon(
                              widget.selectedId == category.id
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                            )
                          : const Icon(Icons.folder_outlined),
                      title: Text(category.name),
                      onTap: widget.selectable
                          ? () => Navigator.of(context)
                              .pop(CategoryChoice(category.id))
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.categoryRename,
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => unawaited(_rename(category)),
                          ),
                          IconButton(
                            tooltip: l10n.categoryDeleteTooltip,
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () =>
                                unawaited(_confirmDelete(category)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.screen,
                StSpacing.sm,
                StSpacing.screen,
                StSpacing.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newController,
                      maxLength: _actions.maxNameLength,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => unawaited(_add()),
                      decoration: InputDecoration(
                        hintText: l10n.categoryNewHint,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: StSpacing.sm),
                  IconButton.filledTonal(
                    tooltip: l10n.categoryAdd,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => unawaited(_add()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Диалог ввода названия. Владеет своим TextEditingController, чтобы тот
/// освобождался вместе с диалогом, а не раньше завершения его анимации.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial, required this.maxLength});

  final String initial;
  final int maxLength;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.categoryRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
