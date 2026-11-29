import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/theme/tokens/radii.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';

/// Карточка. Использовать только там, где нужно сгруппировать содержимое
/// или сделать его нажимаемым; обычный текст и списки — без «коробки».
class StCard extends StatelessWidget {
  const StCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(StSpacing.lg),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: StRadii.lgAll,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
