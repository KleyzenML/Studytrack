import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/features/tasks/data/tasks_repository_impl.dart';
import 'package:studytrack/features/tasks/presentation/tasks_providers.dart';
import 'package:studytrack/shared/widgets/category_picker_sheet.dart';

/// Действия с категориями задач для общего листа выбора.
CategoryActions taskCategoryActions(WidgetRef ref) {
  final repository = ref.read(tasksRepositoryProvider);
  return CategoryActions(
    source: taskCategoriesProvider,
    create: repository.createCategory,
    rename: repository.renameCategory,
    delete: repository.deleteCategory,
    deleteBody: (l10n, name) => l10n.taskCategoryDeleteBody(name),
    maxNameLength: kTaskCategoryNameMax,
  );
}
