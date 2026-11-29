import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:studytrack/app/localization/generated/app_localizations.dart';
import 'package:studytrack/app/router/routes.dart';
import 'package:studytrack/app/theme/tokens/spacing.dart';
import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/journal/domain/journal_entry.dart';
import 'package:studytrack/features/journal/domain/journal_query.dart';
import 'package:studytrack/features/journal/presentation/journal_new_sheet.dart';
import 'package:studytrack/features/journal/presentation/journal_providers.dart';
import 'package:studytrack/features/journal/presentation/journal_tile.dart';
import 'package:studytrack/shared/formatting/date_formatting.dart';
import 'package:studytrack/shared/providers/today_provider.dart';

/// Календарь дневника: месяц с точками на днях с записями и список записей
/// выбранного дня.
class JournalCalendarScreen extends ConsumerStatefulWidget {
  const JournalCalendarScreen({super.key});

  @override
  ConsumerState<JournalCalendarScreen> createState() =>
      _JournalCalendarScreenState();
}

class _JournalCalendarScreenState extends ConsumerState<JournalCalendarScreen> {
  late LocalDate _selected;
  late LocalDate _month; // первое число показанного месяца

  @override
  void initState() {
    super.initState();
    _selected = ref.read(todayProvider);
    _month = LocalDate(_selected.year, _selected.month, 1);
  }

  void _shift(int delta) => setState(() => _month = shiftMonth(_month, delta));

  void _goToday() {
    final today = ref.read(todayProvider);
    setState(() {
      _selected = today;
      _month = LocalDate(today.year, today.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final material = MaterialLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final byDay = ref.watch(journalByDayProvider);

    // firstDayOfWeekIndex: 0 — воскресенье, 1 — понедельник …
    final index = material.firstDayOfWeekIndex;
    final weekStart = index == 0 ? 7 : index;
    final grid = journalMonthGrid(_month.year, _month.month, weekStart: weekStart);
    final dayEntries = byDay[_selected] ?? const <JournalEntry>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.journalCalendarTitle),
        actions: [
          TextButton(
            key: const Key('journal_calendar_today'),
            onPressed: _goToday,
            child: Text(l10n.journalCalendarToday),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.journalCalendarAdd,
        onPressed: () => unawaited(startNewJournalEntry(context, ref, _selected)),
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StSpacing.sm),
            child: Row(
              children: [
                IconButton(
                  key: const Key('journal_month_prev'),
                  tooltip: l10n.journalMonthPrev,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => _shift(-1),
                ),
                Expanded(
                  child: Text(
                    material.formatMonthYear(_month.toDateTime()),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: const Key('journal_month_next'),
                  tooltip: l10n.journalMonthNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => _shift(1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StSpacing.md),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        weekdayShort(l10n, (weekStart - 1 + i) % 7 + 1),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: StSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StSpacing.md),
            child: Column(
              children: [
                for (var week = 0; week < 6; week++)
                  Row(
                    children: [
                      for (var d = 0; d < 7; d++)
                        Expanded(
                          child: _DayCell(
                            date: grid[week * 7 + d],
                            inMonth: grid[week * 7 + d].month == _month.month,
                            isToday: grid[week * 7 + d] == today,
                            isSelected: grid[week * 7 + d] == _selected,
                            hasEntries: byDay.containsKey(grid[week * 7 + d]),
                            onTap: () => setState(() {
                              _selected = grid[week * 7 + d];
                              if (_selected.month != _month.month) {
                                _month = LocalDate(
                                  _selected.year,
                                  _selected.month,
                                  1,
                                );
                              }
                            }),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const Divider(height: StSpacing.xl),
          Expanded(
            child: dayEntries.isEmpty
                ? Center(
                    child: Text(
                      l10n.journalCalendarNoEntries,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      StSpacing.screen,
                      0,
                      StSpacing.screen,
                      96,
                    ),
                    itemCount: dayEntries.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: StSpacing.sm),
                    itemBuilder: (context, i) => JournalTile(
                      entry: dayEntries[i],
                      onTap: () => unawaited(
                        context.push(AppRoutes.journalEntry(dayEntries[i].id)),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.hasEntries,
    required this.onTap,
  });

  final LocalDate date;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final bool hasEntries;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final textColor = isSelected
        ? scheme.onPrimary
        : inMonth
            ? scheme.onSurface
            : scheme.onSurfaceVariant.withValues(alpha: 0.5);

    return InkWell(
      key: Key('journal_day_${date.toIso()}'),
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        height: 48,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? scheme.primary : null,
              border: isToday && !isSelected
                  ? Border.all(color: scheme.primary)
                  : null,
            ),
            // При крупном системном шрифте число с точкой не помещается в
            // круг 40 dp: уменьшаем содержимое, а не ломаем вёрстку.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${date.day}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
                ),
                SizedBox(
                  height: 6,
                  child: hasEntries
                      ? Container(
                          key: Key('journal_dot_${date.toIso()}'),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? scheme.onPrimary
                                : scheme.primary,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
