import '../../../core/utils/day.dart';

/// A relapse on file, as its owner sees it.
class Relapse {
  const Relapse({
    required this.id,
    required this.addictionId,
    required this.occurredAt,
    this.note,
    this.shared = false,
  });

  factory Relapse.fromJson(Map<String, dynamic> json) => Relapse(
    id: json['id'] as String,
    addictionId: json['addiction_id'] as String,
    occurredAt: DateTime.parse(json['occurred_at'] as String),
    note: json['note'] as String?,
    shared: json['shared'] as bool? ?? false,
  );

  final String id;
  final String addictionId;
  final DateTime occurredAt;
  final String? note;
  final bool shared;
}

/// An addiction followed in a history, since [since].
class Track {
  const Track({required this.id, required this.label, required this.since});

  final String id;
  final String label;
  final DateTime since;
}

/// When and on which addiction: all a calendar or a chart needs.
class RelapseMark {
  const RelapseMark({required this.trackId, required this.at});

  final String trackId;
  final DateTime at;
}

/// Everything the calendar and the trends are drawn from, for oneself or for
/// another player.
class History {
  const History({
    required this.tracks,
    required this.relapses,
    required this.sportDays,
    this.sportSince,
  });

  static const empty = History(tracks: [], relapses: [], sportDays: {});

  final List<Track> tracks;
  final List<RelapseMark> relapses;

  /// Days with sport, as [dayKey]s.
  final Set<String> sportDays;

  /// When sport started to be followed; null when it is not.
  final DateTime? sportSince;

  bool get followsSport => sportSince != null || sportDays.isNotEmpty;

  /// The same history for some addictions only.
  History only(Set<String> trackIds) => History(
    tracks: tracks.where((t) => trackIds.contains(t.id)).toList(),
    relapses: relapses.where((r) => trackIds.contains(r.trackId)).toList(),
    sportDays: sportDays,
    sportSince: sportSince,
  );

  /// First day worth reading: the oldest addiction, or an older relapse added
  /// afterwards.
  DateTime? get since {
    DateTime? first;
    for (final moment in [...tracks.map((t) => t.since), ...relapses.map((r) => r.at)]) {
      if (first == null || moment.isBefore(first)) first = moment;
    }
    return first == null ? null : dayOf(first);
  }

  /// First day sport can be read, including days corrected afterwards.
  DateTime? get sportFrom {
    var first = sportSince == null ? null : dayOf(sportSince!);
    for (final key in sportDays) {
      final day = parseDay(key);
      if (first == null || day.isBefore(first)) first = day;
    }
    return first;
  }

  Map<String, int> get relapsesPerDay {
    final counts = <String, int>{};
    for (final r in relapses) {
      final key = dayKey(r.at);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}

/// [day] moved by [days], safe across clock changes.
DateTime addDays(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

/// Number of calendar days from [from] to [to].
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

/// One day of the calendar.
class CalendarDay {
  const CalendarDay({
    required this.day,
    required this.relapses,
    required this.sport,
    required this.isToday,
    required this.isFuture,
    required this.isTracked,
  });

  final DateTime day;
  final int relapses;
  final bool sport;
  final bool isToday;
  final bool isFuture;

  /// False before anything was followed: the day says nothing.
  final bool isTracked;
}

/// A month of a [History], Monday first.
class CalendarMonth {
  CalendarMonth._(this.month, this.days);

  factory CalendarMonth.of(History history, DateTime month, DateTime today) {
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final now = dayOf(today);
    final counts = history.relapsesPerDay;
    final since = history.since;
    return CalendarMonth._(first, [
      for (var d = 1; d <= last.day; d++)
        () {
          final day = DateTime(first.year, first.month, d);
          final key = dayKey(day);
          return CalendarDay(
            day: day,
            relapses: counts[key] ?? 0,
            sport: history.sportDays.contains(key),
            isToday: day == now,
            isFuture: day.isAfter(now),
            isTracked: since != null && !day.isBefore(since) && !day.isAfter(now),
          );
        }(),
    ]);
  }

  final DateTime month;
  final List<CalendarDay> days;

  /// Empty cells before the 1st.
  int get leadingBlanks => month.weekday - DateTime.monday;

  int get cleanDays => days.where((d) => d.isTracked && d.relapses == 0).length;
  int get sportDays => days.where((d) => d.sport && !d.isFuture).length;
  bool get hasTrackedDays => days.any((d) => d.isTracked);
}
