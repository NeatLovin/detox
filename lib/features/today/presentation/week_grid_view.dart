import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/marks.dart';
import '../domain/week_grid.dart';

/// What the grid needs to draw and open one line.
class WeekGridRow {
  const WeekGridRow({
    required this.line,
    required this.label,
    required this.doneColor,
    required this.onTap,
    this.isHabit = true,
  });

  final WeekLine line;
  final String label;

  /// Color of a day done, for a habit.
  final Color doneColor;
  final VoidCallback? onTap;
  final bool isHabit;
}

/// Last seven days at a glance. The whole line is the tap target: today's
/// value for a habit, the details for an addiction.
class WeekGridView extends StatelessWidget {
  const WeekGridView({super.key, required this.days, required this.rows, required this.hasSport});

  final List<DateTime> days;
  final List<WeekGridRow> rows;
  final bool hasSport;

  static const _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        // The label keeps about a third of the line.
        final cell = math.min(
          30.0,
          (constraints.maxWidth - 96 - _gap * days.length) / days.length,
        );
        Widget line(Widget label, List<Widget> cells) => Row(
          children: [
            Expanded(child: label),
            for (final w in cells) ...[
              const SizedBox(width: _gap),
              SizedBox(width: cell, child: w),
            ],
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: line(Text(l10n.homeWeekTitle, style: text.bodySmall), [
                for (final (i, day) in days.indexed)
                  Text(
                    l10n.weekdayLetter('${day.weekday - 1}'),
                    textAlign: TextAlign.center,
                    style: i == days.length - 1
                        ? text.bodySmall?.copyWith(color: c.ink, fontWeight: FontWeight.w700)
                        : text.bodySmall,
                  ),
              ]),
            ),
            const SizedBox(height: 4),
            for (final row in rows)
              Semantics(
                button: row.onTap != null,
                label: _describe(l10n, row),
                excludeSemantics: true,
                child: InkWell(
                  onTap: row.onTap,
                  child: SizedBox(
                    height: 44,
                    child: line(
                      Text(
                        row.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      [
                        for (final (i, state) in row.line.states.indexed)
                          _Cell(
                            state: state,
                            size: cell,
                            doneColor: row.doneColor,
                            isToday: i == days.length - 1,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            ExcludeSemantics(
              child: Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  _Legend(mark: DotMark(color: c.relapse), label: l10n.legendRelapse),
                  if (hasSport)
                    _Legend(mark: SquareMark(color: c.sport), label: l10n.legendSport),
                  if (rows.any((r) => r.isHabit && r.doneColor == c.goal))
                    _Legend(mark: SquareMark(color: c.goal), label: l10n.legendGoal),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _describe(AppLocalizations l10n, WeekGridRow row) {
    final hits = [
      for (final (i, state) in row.line.states.indexed)
        if (state == (row.isHabit ? DayState.done : DayState.relapse)) formatDayLong(days[i]),
    ];
    final what = row.isHabit ? l10n.gridDone(hits.length) : l10n.gridRelapses(hits.length);
    return [row.label, what, ...hits].join(', ');
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.state,
    required this.size,
    required this.doneColor,
    required this.isToday,
  });

  final DayState state;
  final double size;
  final Color doneColor;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: switch (state) {
            DayState.clean || DayState.relapse => c.day,
            DayState.done => doneColor,
            DayState.untracked || DayState.open => null,
          },
          borderRadius: BorderRadius.circular(7),
          border: isToday
              ? Border.all(color: c.ink, width: 2)
              : state == DayState.open
              ? Border.all(color: c.hollow, width: 1.5)
              : null,
        ),
        child: state == DayState.relapse ? DotMark(color: c.relapse, size: size / 2) : null,
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.mark, required this.label});

  final Widget mark;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      mark,
      const SizedBox(width: 7),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
