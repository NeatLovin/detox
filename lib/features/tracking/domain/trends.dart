import 'dart:math' as math;

import '../../../core/utils/day.dart';
import 'history.dart';

/// "When do I relapse?" — by weekday and by quarter of the day. A moment is
/// only named when it clearly stands out of enough relapses.
class Moments {
  const Moments({
    required this.byWeekday,
    required this.bySlot,
    this.topWeekday,
    this.topSlot,
  });

  factory Moments.of(History history, DateTime today) {
    final now = dayOf(today);
    final weekdays = List.filled(7, 0);
    final slots = List.filled(4, 0);
    for (final r in history.relapses) {
      if (daysBetween(dayOf(r.at), now) >= windowWeeks * 7) continue;
      final local = r.at.toLocal();
      weekdays[local.weekday - 1]++;
      slots[local.hour ~/ 6]++;
    }
    return Moments(
      byWeekday: weekdays,
      bySlot: slots,
      topWeekday: _standout(weekdays),
      topSlot: _standout(slots),
    );
  }

  static const windowWeeks = 12;

  /// Under this many relapses, any pattern would be chance.
  static const minRelapses = 8;

  /// Monday first.
  final List<int> byWeekday;

  /// 0 h to 6 h, 6 h to 12 h, 12 h to 18 h, 18 h to 24 h.
  final List<int> bySlot;
  final int? topWeekday;
  final int? topSlot;

  int get total => byWeekday.fold(0, (sum, n) => sum + n);
  bool get hasEnough => total >= minRelapses;

  /// Index well above the average and ahead of the second by two or more.
  static int? _standout(List<int> counts) {
    final total = counts.fold(0, (sum, n) => sum + n);
    if (total < minRelapses) return null;
    final sorted = [...counts]..sort((a, b) => b.compareTo(a));
    final top = sorted[0];
    if (top - sorted[1] < 2 || top < 1.5 * total / counts.length) return null;
    return counts.indexOf(top);
  }
}

enum SportVerdict { notEnoughDays, fewer, more, same }

/// "Does sport help?" — share of days with a relapse, with and without sport,
/// over the last [windowDays] days.
class SportEffect {
  const SportEffect({
    required this.sportDays,
    required this.sportRelapseDays,
    required this.otherDays,
    required this.otherRelapseDays,
  });

  factory SportEffect.of(History history, DateTime today) {
    final now = dayOf(today);
    final counts = history.relapsesPerDay;
    final since = history.since;
    final sportFrom = history.sportFrom;
    var sport = 0, sportRelapse = 0, other = 0, otherRelapse = 0;
    if (since != null && sportFrom != null) {
      for (var i = 0; i < windowDays; i++) {
        final day = addDays(now, -i);
        if (day.isBefore(since) || day.isBefore(sportFrom)) break;
        final key = dayKey(day);
        final relapsed = (counts[key] ?? 0) > 0;
        if (history.sportDays.contains(key)) {
          sport++;
          if (relapsed) sportRelapse++;
        } else {
          other++;
          if (relapsed) otherRelapse++;
        }
      }
    }
    return SportEffect(
      sportDays: sport,
      sportRelapseDays: sportRelapse,
      otherDays: other,
      otherRelapseDays: otherRelapse,
    );
  }

  static const windowDays = 30;
  static const minDaysPerGroup = 5;
  static const minRelapseDays = 3;

  final int sportDays;
  final int sportRelapseDays;
  final int otherDays;
  final int otherRelapseDays;

  /// A difference is named when one rate is at least twice the other.
  SportVerdict get verdict {
    if (sportDays < minDaysPerGroup ||
        otherDays < minDaysPerGroup ||
        sportRelapseDays + otherRelapseDays < minRelapseDays) {
      return SportVerdict.notEnoughDays;
    }
    final withSport = sportRelapseDays / sportDays;
    final without = otherRelapseDays / otherDays;
    if (withSport * 2 <= without) return SportVerdict.fewer;
    if (without * 2 <= withSport) return SportVerdict.more;
    return SportVerdict.same;
  }

  /// True while the gap could well be chance: one-sided Fisher exact test
  /// above 5 %.
  bool get maybeChance {
    final relapses = sportRelapseDays + otherRelapseDays;
    final total = sportDays + otherDays;
    if (total == 0 || relapses == 0) return true;
    final fewer = verdict != SportVerdict.more;
    var p = 0.0;
    final low = math.max(0, relapses - otherDays);
    final high = math.min(relapses, sportDays);
    for (var k = low; k <= high; k++) {
      if (fewer ? k <= sportRelapseDays : k >= sportRelapseDays) {
        p += math.exp(
          _logChoose(sportDays, k) +
              _logChoose(otherDays, relapses - k) -
              _logChoose(total, relapses),
        );
      }
    }
    return p > 0.05;
  }

  static double _logChoose(int n, int k) {
    var sum = 0.0;
    for (var i = 1; i <= k; i++) {
      sum += math.log(n - k + i) - math.log(i);
    }
    return sum;
  }
}

/// Relapses of one Monday-to-Sunday week.
class WeekCount {
  const WeekCount({required this.start, required this.count, required this.isRecent});

  final DateTime start;
  final int count;

  /// Starts within the last 30 days.
  final bool isRecent;

  /// The month a week belongs to is its Thursday's.
  int get month => addDays(start, 3).month;
}

enum EvolutionVerdict { tooEarly, fewer, more, same, none }

/// "Is it getting better?" — the last 30 days against the 30 before.
class Evolution {
  const Evolution({
    required this.weeks,
    required this.recent,
    required this.previous,
    required this.followedDays,
  });

  factory Evolution.of(History history, DateTime today) {
    final now = dayOf(today);
    final since = history.since;
    final days = [for (final r in history.relapses) dayOf(r.at)];
    int within(int from, int to) => days.where((d) {
      final age = daysBetween(d, now);
      return age >= from && age < to;
    }).length;

    final monday = addDays(now, -(now.weekday - DateTime.monday));
    final weeks = <WeekCount>[];
    for (var i = maxWeeks - 1; i >= 0; i--) {
      final start = addDays(monday, -7 * i);
      final end = addDays(start, 7);
      if (since == null || !end.isAfter(since)) continue;
      weeks.add(
        WeekCount(
          start: start,
          count: days.where((d) => !d.isBefore(start) && d.isBefore(end)).length,
          isRecent: daysBetween(start, now) < 30,
        ),
      );
    }
    return Evolution(
      weeks: weeks,
      recent: within(0, 30),
      previous: within(30, 60),
      followedDays: since == null ? 0 : daysBetween(since, now) + 1,
    );
  }

  static const maxWeeks = 11;

  final List<WeekCount> weeks;
  final int recent;
  final int previous;
  final int followedDays;

  int get difference => (recent - previous).abs();

  EvolutionVerdict get verdict {
    if (followedDays < 60) return EvolutionVerdict.tooEarly;
    if (recent == 0 && previous == 0) return EvolutionVerdict.none;
    if (recent < previous) return EvolutionVerdict.fewer;
    if (recent > previous) return EvolutionVerdict.more;
    return EvolutionVerdict.same;
  }
}
