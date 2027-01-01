import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/marks.dart';
import '../../domain/leaderboard.dart';

/// The ranking as a plain table, one line per player.
class RankTable extends StatelessWidget {
  const RankTable({
    super.key,
    required this.entries,
    required this.me,
    required this.onTap,
    this.sportDays,
  });

  final List<LeaderboardEntry> entries;
  final String? me;
  final ValueChanged<LeaderboardEntry> onTap;

  /// Sport days of the week per player; null shows levels instead.
  final Map<String, int>? sportDays;

  static const _valueWidth = 68.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWeek = sportDays != null;
    final head = Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500);
    return Column(
      children: [
        ExcludeSemantics(
          child: _Line(
            minHeight: 28,
            children: [
              Expanded(
                child: Text(
                  isWeek ? l10n.leaderboardWeekPeriod : l10n.leaderboardAllTimePeriod,
                  style: head,
                ),
              ),
              _Value(isWeek ? l10n.leaderboardSportColumn : l10n.leaderboardLevelColumn, head),
              _Value(l10n.leaderboardXpColumn, head),
            ],
          ),
        ),
        for (final entry in entries) _row(context, entry),
      ],
    );
  }

  Widget _row(BuildContext context, LeaderboardEntry entry) {
    final l10n = context.l10n;
    final c = context.colors;
    final isMe = entry.userId == me;
    final canOpen = isMe || !entry.isPrivate;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
    );
    final sport = sportDays?[entry.userId];
    return Semantics(
      button: true,
      label: [
        l10n.rankSemantics(entry.rank, entry.username),
        if (sportDays == null) l10n.playerLevel(entry.level),
        if (sport != null) l10n.trackingSportOnly(sport),
        l10n.leaderboardXp(entry.xp),
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onTap(entry),
        child: _Line(
          minHeight: 60,
          children: [
            SizedBox(
              width: 24,
              child: Text('${entry.rank}', style: style?.copyWith(color: c.muted)),
            ),
            InitialAvatar(name: entry.username, isMe: isMe),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      entry.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    canOpen ? Icons.chevron_right : Icons.lock_outline,
                    size: canOpen ? 20 : 16,
                    color: c.muted,
                  ),
                ],
              ),
            ),
            // A hidden history is not a zero.
            _Value(
              sportDays == null
                  ? '${entry.level}'
                  : sport == null
                  ? '–'
                  : '$sport',
              style,
            ),
            _Value(formatCount(entry.xp), style),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.minHeight, required this.children});

  final double minHeight;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.line)),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Row(children: children),
    ),
  );
}

class _Value extends StatelessWidget {
  const _Value(this.text, this.style);

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: RankTable._valueWidth,
    child: Text(text, textAlign: TextAlign.end, maxLines: 1, style: style),
  );
}
