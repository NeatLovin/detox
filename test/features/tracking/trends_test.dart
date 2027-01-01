import 'package:detox/core/utils/day.dart';
import 'package:detox/features/tracking/domain/history.dart';
import 'package:detox/features/tracking/domain/trends.dart';
import 'package:flutter_test/flutter_test.dart';

/// Thursday.
final today = DateTime(2026, 12, 31);

History history(List<DateTime> relapses, {Set<String> sport = const {}, DateTime? since}) =>
    History(
      tracks: [Track(id: 'a', label: 'Snus', since: since ?? DateTime(2026, 9, 1))],
      relapses: [for (final at in relapses) RelapseMark(trackId: 'a', at: at)],
      sportDays: sport,
      sportSince: sport.isEmpty ? null : DateTime(2026, 9, 1),
    );

DateTime daysAgo(int days, [int hour = 12]) =>
    addDays(today, -days).add(Duration(hours: hour));

String keyOf(int days) => dayKey(addDays(today, -days));

void main() {
  group('Moments', () {
    test('names a day and a time that stand out', () {
      // Saturdays at 21 h, plus a few others.
      final m = Moments.of(
        history([
          for (final w in [5, 12, 19, 26, 33]) daysAgo(w, 21),
          daysAgo(3, 20),
          daysAgo(1, 9),
          daysAgo(8, 14),
        ]),
        today,
      );
      expect(m.total, 8);
      expect(m.byWeekday[5], 5);
      expect(m.topWeekday, 5);
      expect(m.topSlot, 3);
    });

    test('says nothing under 8 relapses, however regular', () {
      final m = Moments.of(history([for (var i = 0; i < 7; i++) daysAgo(5 + 7 * i, 21)]), today);
      expect(m.hasEnough, isFalse);
      expect(m.topWeekday, isNull);
      expect(m.topSlot, isNull);
    });

    test('says nothing when relapses are spread out', () {
      final m = Moments.of(
        history([for (var i = 0; i < 14; i++) daysAgo(i, (i % 4) * 6)]),
        today,
      );
      expect(m.hasEnough, isTrue);
      expect(m.topWeekday, isNull);
      expect(m.topSlot, isNull);
    });

    test('forgets relapses older than 12 weeks', () {
      expect(Moments.of(history([daysAgo(83), daysAgo(84)]), today).total, 1);
    });
  });

  group('SportEffect', () {
    Set<String> sportOn(Iterable<int> days) => {for (final d in days) keyOf(d)};

    test('fewer relapses on sport days, maybe by chance', () {
      // 12 sport days with 1 relapse, 18 others with 4.
      final sport = sportOn([for (var i = 0; i < 12; i++) i * 2]);
      final e = SportEffect.of(
        history([daysAgo(2), daysAgo(1), daysAgo(5), daysAgo(9), daysAgo(25)], sport: sport),
        today,
      );
      expect((e.sportDays, e.sportRelapseDays), (12, 1));
      expect((e.otherDays, e.otherRelapseDays), (18, 4));
      expect(e.verdict, SportVerdict.fewer);
      expect(e.maybeChance, isTrue);
    });

    test('a strong difference is not called chance', () {
      const e = SportEffect(sportDays: 15, sportRelapseDays: 0, otherDays: 15, otherRelapseDays: 9);
      expect(e.verdict, SportVerdict.fewer);
      expect(e.maybeChance, isFalse);
      const opposite = SportEffect(
        sportDays: 15,
        sportRelapseDays: 9,
        otherDays: 15,
        otherRelapseDays: 0,
      );
      expect(opposite.verdict, SportVerdict.more);
      expect(opposite.maybeChance, isFalse);
    });

    test('close rates are no difference', () {
      const e = SportEffect(sportDays: 10, sportRelapseDays: 2, otherDays: 20, otherRelapseDays: 5);
      expect(e.verdict, SportVerdict.same);
    });

    test('waits for enough days and relapses', () {
      const fewDays = SportEffect(
        sportDays: 4,
        sportRelapseDays: 0,
        otherDays: 26,
        otherRelapseDays: 10,
      );
      expect(fewDays.verdict, SportVerdict.notEnoughDays);
      const fewRelapses = SportEffect(
        sportDays: 15,
        sportRelapseDays: 0,
        otherDays: 15,
        otherRelapseDays: 2,
      );
      expect(fewRelapses.verdict, SportVerdict.notEnoughDays);
    });

    test('only counts days followed on both sides', () {
      final h = History(
        tracks: [Track(id: 'a', label: 'Snus', since: daysAgo(9))],
        relapses: const [],
        sportDays: {keyOf(0)},
        sportSince: daysAgo(19),
      );
      final e = SportEffect.of(h, today);
      expect(e.sportDays + e.otherDays, 10);
    });
  });

  group('Evolution', () {
    test('compares the last 30 days with the 30 before', () {
      final e = Evolution.of(
        history([daysAgo(0), daysAgo(29), daysAgo(30), daysAgo(45), daysAgo(59), daysAgo(60)]),
        today,
      );
      expect((e.recent, e.previous), (2, 3));
      expect(e.verdict, EvolutionVerdict.fewer);
      expect(e.difference, 1);
    });

    test('needs two months of tracking', () {
      final e = Evolution.of(history([daysAgo(3)], since: daysAgo(40)), today);
      expect(e.verdict, EvolutionVerdict.tooEarly);
      expect(Evolution.of(history(const []), today).verdict, EvolutionVerdict.none);
    });

    test('weeks run from Monday, the current one last', () {
      final e = Evolution.of(history([daysAgo(0), daysAgo(3), daysAgo(4)]), today);
      expect(e.weeks, hasLength(Evolution.maxWeeks));
      expect(e.weeks.last.start, DateTime(2026, 12, 28));
      expect(e.weeks.last.count, 2);
      expect(e.weeks[e.weeks.length - 2].count, 1);
      expect(e.weeks.last.isRecent, isTrue);
      expect(e.weeks.first.isRecent, isFalse);
      // 28 December to 3 January: its Thursday is in December.
      expect(e.weeks.last.month, 12);
    });

    test('does not draw weeks before the start', () {
      final e = Evolution.of(history(const [], since: DateTime(2026, 12, 16)), today);
      expect(e.weeks.first.start, DateTime(2026, 12, 14));
    });
  });
}
