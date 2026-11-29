import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/theme/tokens/spacing.dart';

/// Заголовок раздела внутри экрана.
class StSectionHeader extends StatelessWidget {
  const StSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: StSpacing.md),
        child: Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
