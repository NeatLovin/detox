import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/marks.dart';
import '../../../../shared/widgets/rows.dart';
import '../../domain/history.dart';
import 'month_calendar.dart';
import 'trend_sections.dart';

/// Calendar, filters and trends of a history: the whole "Suivi" tab, and the
/// main part of another player's page.
class HistoryView extends StatefulWidget {
  const HistoryView({
    super.key,
    required this.history,
    required this.today,
    this.isMine = true,
    this.onDayTap,
  });

  final History history;
  final DateTime today;
  final bool isMine;
  final ValueChanged<DateTime>? onDayTap;

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  late DateTime _month = DateTime(widget.today.year, widget.today.month);
  bool _showSport = true;
  final _hidden = <String>{};

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final all = widget.history;
    final shown = all.only({
      for (final t in all.tracks)
        if (!_hidden.contains(t.id)) t.id,
    });
    final calendar = CalendarMonth.of(
      _showSport
          ? shown
          : History(tracks: shown.tracks, relapses: shown.relapses, sportDays: const {}),
      _month,
      widget.today,
    );
    final current = DateTime(widget.today.year, widget.today.month);
    final first = [
      if (all.since case final since?) since,
      if (all.sportFrom case final from?) from,
    ].fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
    // One's own past can be corrected up to a year back.
    final oldest = widget.onDayTap != null
        ? DateTime(current.year, current.month - 11)
        : first == null
        ? current
        : DateTime(first.year, first.month);
    final canGoBack = _month.isAfter(oldest);

    final tracked = calendar.hasTrackedDays;
    final parts = [
      if (tracked) l10n.trackingCleanDays(calendar.cleanDays),
      if (_showSport && all.followsSport)
        tracked
            ? l10n.trackingSportDays(calendar.sportDays)
            : l10n.trackingSportOnly(calendar.sportDays),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  formatMonth(_month, widget.today),
                  style: widget.isMine ? text.headlineLarge : text.headlineSmall,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.trackingPreviousMonth,
              onPressed: canGoBack ? () => _move(-1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l10n.trackingNextMonth,
              onPressed: _month.isBefore(current) ? () => _move(1) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (all.followsSport)
              Pill(
                label: l10n.trackingSport,
                mark: SquareMark(color: c.sport),
                selected: _showSport,
                onTap: () => setState(() => _showSport = !_showSport),
              ),
            for (final t in all.tracks)
              Pill(
                label: t.label,
                mark: DotMark(color: c.relapse),
                selected: !_hidden.contains(t.id),
                onTap: () => setState(
                  () => _hidden.contains(t.id) ? _hidden.remove(t.id) : _hidden.add(t.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        MonthCalendar(month: calendar, onDayTap: widget.onDayTap),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(capitalize(l10n.trackingSummary(parts.join(', '))), style: text.bodyLarge),
        ],
        const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider()),
        TrendSections(history: shown, today: widget.today, isMine: widget.isMine),
      ],
    );
  }
}
