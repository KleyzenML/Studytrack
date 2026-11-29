import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';

/// Каркас с нижней панелью (5 вкладок) и боковым меню.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final tabs = <({String label, IconData icon, IconData selectedIcon})>[
      (
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      (
        label: l10n.navJournal,
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
      ),
      (
        label: l10n.navNotes,
        icon: Icons.sticky_note_2_outlined,
        selectedIcon: Icons.sticky_note_2_rounded,
      ),
      (
        label: l10n.navTasks,
        icon: Icons.check_circle_outline_rounded,
        selectedIcon: Icons.check_circle_rounded,
      ),
      (
        label: l10n.navGoals,
        icon: Icons.flag_outlined,
        selectedIcon: Icons.flag_rounded,
      ),
    ];
    final index = navigationShell.currentIndex;

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            key: const Key('open_drawer_button'),
            icon: const Icon(Icons.menu_rounded),
            tooltip: l10n.menuTooltip,
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(tabs[index].label),
      ),
      drawer: const _AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          // Повторное нажатие на текущую вкладку возвращает её к началу.
          navigationShell.goBranch(i, initialLocation: i == index);
        },
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    void open(String route) {
      Navigator.of(context).pop(); // закрыть меню
      unawaited(context.push(route));
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(StSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StSpacing.sm,
                StSpacing.lg,
                StSpacing.sm,
                StSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: StSpacing.xs),
                  Text(
                    l10n.appSlogan,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            const SizedBox(height: StSpacing.sm),
            ListTile(
              leading: const Icon(Icons.insights_rounded),
              title: Text(l10n.menuAnalytics),
              onTap: () => open(AppRoutes.analytics),
            ),
            ListTile(
              key: const Key('drawer_letters'),
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text(l10n.menuLetters),
              onTap: () => open(AppRoutes.letters),
            ),
            ListTile(
              key: const Key('drawer_trash'),
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(l10n.menuTrash),
              onTap: () => open(AppRoutes.trash),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: Text(l10n.menuSettings),
              onTap: () => open(AppRoutes.settings),
            ),
          ],
        ),
      ),
    );
  }
}
