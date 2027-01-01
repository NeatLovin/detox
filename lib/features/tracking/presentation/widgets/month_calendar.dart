import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/marks.dart';
import '../../domain/history.dart';

/// A month as a grid: blue for sport, an amber disc for a relapse.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({super.key, required this.month, this.onDayTap});

  final CalendarMonth month;

  /// Null when the calendar is only looked at.
  final ValueChanged<DateTime>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cells = <Widget?>[
      for (var i = 0; i < month.leadingBlanks; i++) null,
      for (final day in month.days)
        _DayCell(
          day: day,
          onTap: onDayTap == null || day.isFuture ? null : () => onDayTap!(day.day),
        ),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var d = 0; d < 7; d++)
                Expanded(
                  child: Text(
                    l10n.weekdayLetter('$d'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        for (var row = 0; row < cells.length; row += 7)
          Row(
            children: [
              for (final cell in cells.sublist(row, row + 7))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: cell ?? const SizedBox(height: 46),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, this.onTap});

  final CalendarDay day;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final blank = !day.isTracked && !day.sport && day.relapses == 0;
    return Semantics(
      button: onTap != null,
      label: [
        formatDayLong(day.day),
        if (day.sport) l10n.trackingSport,
        if (day.relapses > 0) l10n.trackingRelapseCount(day.relapses),
      ].join(', '),
      excludeSemantics: true,
      child: Material(
        color: day.sport
            ? c.sport
            : blank
            ? Colors.transparent
            : c.day,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
          side: day.isToday ? BorderSide(color: c.ink, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day.day}',
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    height: 16 / 15,
                    fontWeight: day.sport || day.isToday ? FontWeight.w600 : FontWeight.w500,
                    color: day.sport
                        ? c.onSport
                        : blank
                        ? c.muted
                        : c.ink,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 11,
                  child: day.relapses > 0 ? DotMark(color: c.relapse, size: 11) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
