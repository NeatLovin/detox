import 'package:flutter/material.dart';

import '../../../../core/utils/day.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/history.dart';
import '../../domain/trends.dart';

/// The three questions a history answers. Each one says its answer in words,
/// then shows the figures behind it.
class TrendSections extends StatelessWidget {
  const TrendSections({super.key, required this.history, required this.today, this.isMine = true});

  final History history;
  final DateTime today;

  /// Wording for one's own history, or for another player's.
  final bool isMine;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _MomentsSection(moments: Moments.of(history, today), isMine: isMine),
      if (history.followsSport) ...[
        const _Separator(),
        _SportSection(effect: SportEffect.of(history, today), isMine: isMine),
      ],
      const _Separator(),
      _EvolutionSection(evolution: Evolution.of(history, today), isMine: isMine),
    ],
  );
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.symmetric(vertical: 22), child: Divider());
}

class _Question extends StatelessWidget {
  const _Question({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: text.labelMedium?.copyWith(color: context.colors.muted)),
        const SizedBox(height: 2),
        Semantics(header: true, child: Text(answer, style: text.titleLarge)),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

class _MomentsSection extends StatelessWidget {
  const _MomentsSection({required this.moments, required this.isMine});

  final Moments moments;
  final bool isMine;

  String _answer(AppLocalizations l10n) {
    if (moments.total == 0) return l10n.trendMomentsNone;
    if (!moments.hasEnough) return l10n.trendMomentsFew;
    final day = moments.topWeekday == null ? null : l10n.weekdayName('${moments.topWeekday}');
    final slot = moments.topSlot == null ? null : l10n.trendSlot('${moments.topSlot}');
    return switch ((day, slot)) {
      (final d?, final s?) => l10n.trendMomentsBoth(d, s),
      (final d?, null) => l10n.trendMomentsDay(d),
      (null, final s?) => l10n.trendMomentsSlot(s),
      _ => l10n.trendMomentsSpread,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Question(
          question: isMine ? l10n.trendMomentsQuestion : l10n.trendMomentsQuestionOther,
          answer: _answer(l10n),
        ),
        if (moments.total > 0) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 19,
                child: _Bars(
                  bars: [
                    for (var d = 0; d < 7; d++)
                      _Bar(
                        value: moments.byWeekday[d],
                        label: l10n.weekdayLetter('$d'),
                        strong: d == moments.topWeekday,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 13,
                child: _Bars(
                  bars: [
                    for (var s = 0; s < 4; s++)
                      _Bar(
                        value: moments.bySlot[s],
                        label: l10n.trendHour(s * 6),
                        strong: s == moments.topSlot,
                      ),
                  ],
                ),
              ),
            ],
          ),
          _Note(
            moments.hasEnough
                ? l10n.trendMomentsLegend(Moments.windowWeeks)
                : l10n.trendMomentsNeeds(Moments.minRelapses),
          ),
        ],
      ],
    );
  }
}

class _SportSection extends StatelessWidget {
  const _SportSection({required this.effect, required this.isMine});

  final SportEffect effect;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final verdict = effect.verdict;
    final answer = switch (verdict) {
      SportVerdict.notEnoughDays => l10n.trendSportFew,
      SportVerdict.fewer => isMine ? l10n.trendSportFewer : l10n.trendSportFewerOther,
      SportVerdict.more => isMine ? l10n.trendSportMore : l10n.trendSportMoreOther,
      SportVerdict.same => l10n.trendSportSame,
    };
    final named = verdict == SportVerdict.fewer || verdict == SportVerdict.more;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Question(
          question: isMine ? l10n.trendSportQuestion : l10n.trendSportQuestionOther,
          answer: answer,
        ),
        if (effect.sportDays + effect.otherDays > 0) ...[
          const SizedBox(height: 14),
          _UnitRow(
            label: l10n.trendWithSport,
            days: effect.sportDays,
            relapses: effect.sportRelapseDays,
          ),
          const SizedBox(height: 14),
          _UnitRow(
            label: l10n.trendWithoutSport,
            days: effect.otherDays,
            relapses: effect.otherRelapseDays,
          ),
        ],
        _Note(
          named && effect.maybeChance
              ? l10n.trendSportChance(SportEffect.windowDays)
              : l10n.trendSportLegend(SportEffect.windowDays),
        ),
      ],
    );
  }
}

/// One square per day, amber for the days with a relapse.
class _UnitRow extends StatelessWidget {
  const _UnitRow({required this.label, required this.days, required this.relapses});

  final String label;
  final int days;
  final int relapses;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text(context.l10n.trendRatio(relapses, days), style: text.bodySmall),
              ],
            ),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < days; i++)
                    SizedBox.square(
                      dimension: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i < relapses ? c.relapse : c.day,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EvolutionSection extends StatelessWidget {
  const _EvolutionSection({required this.evolution, required this.isMine});

  final Evolution evolution;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answer = switch (evolution.verdict) {
      EvolutionVerdict.tooEarly => l10n.trendEvolutionEarly(evolution.recent),
      EvolutionVerdict.fewer => l10n.trendEvolutionFewer(evolution.difference),
      EvolutionVerdict.more => l10n.trendEvolutionMore(evolution.difference),
      EvolutionVerdict.same => l10n.trendEvolutionSame,
      EvolutionVerdict.none => l10n.trendEvolutionNone,
    };
    final weeks = evolution.weeks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Question(
          question: isMine ? l10n.trendEvolutionQuestion : l10n.trendEvolutionQuestionOther,
          answer: answer,
        ),
        if (weeks.any((w) => w.count > 0)) ...[
          const SizedBox(height: 12),
          _Bars(
            bars: [
              for (final (i, w) in weeks.indexed)
                _Bar(
                  value: w.count,
                  // Each month is named once, under its first week.
                  label: i == 0 || weeks[i - 1].month != w.month
                      ? formatMonthShort(addDays(w.start, 3))
                      : '',
                  strong: w.isRecent,
                ),
            ],
          ),
          _Note(l10n.trendEvolutionLegend),
        ],
      ],
    );
  }
}

class _Bar {
  const _Bar({required this.value, required this.label, required this.strong});

  final int value;
  final String label;
  final bool strong;
}

/// Small bar chart with the value on every bar, so no axis is needed.
class _Bars extends StatelessWidget {
  const _Bars({required this.bars});

  final List<_Bar> bars;

  static const _height = 64.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final top = bars.fold(1, (max, b) => b.value > max ? b.value : max);
    return Semantics(
      label: [
        for (final b in bars)
          if (b.label.isNotEmpty) '${b.label} ${b.value}' else '${b.value}',
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, b) in bars.indexed) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${b.value}',
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: text.labelSmall?.copyWith(
                      fontWeight: b.strong ? FontWeight.w700 : FontWeight.w500,
                      color: b.strong ? c.ink : c.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: b.value == 0 ? 2 : _height * b.value / top,
                    decoration: BoxDecoration(
                      color: b.strong ? c.relapse : c.relapseSoft,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 16,
                    child: OverflowBox(
                      minWidth: 0,
                      maxWidth: 60,
                      alignment: Alignment.center,
                      child: Text(
                        b.label,
                        maxLines: 1,
                        softWrap: false,
                        textScaler: TextScaler.noScaling,
                        style: text.labelSmall?.copyWith(
                          color: c.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
