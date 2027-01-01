import 'package:detox/features/tracking/domain/history.dart';
import 'package:flutter_test/flutter_test.dart';

History history({
  List<DateTime> relapses = const [],
  Set<String> sport = const {},
  DateTime? since,
  DateTime? sportSince,
}) => History(
  tracks: [Track(id: 'a', label: 'Snus', since: since ?? DateTime(2026, 10, 20, 18))],
  relapses: [for (final at in relapses) RelapseMark(trackId: 'a', at: at)],
  sportDays: sport,
  sportSince: sportSince,
);

void main() {
  final today = DateTime(2026, 12, 31);

  group('CalendarMonth', () {
    test('starts on Monday and covers the month', () {
      final december = CalendarMonth.of(history(), DateTime(2026, 12), today);
      // 1 December 2026 is a Tuesday.
      expect(december.leadingBlanks, 1);
      expect(december.days, hasLength(31));
      expect(december.days.last.isToday, isTrue);
      expect(CalendarMonth.of(history(), DateTime(2027, 2), today).days, hasLength(28));
    });

    test('counts days without relapse and with sport', () {
      final month = CalendarMonth.of(
        history(
          relapses: [
            DateTime(2026, 12, 5, 21),
            DateTime(2026, 12, 5, 23),
            DateTime(2026, 12, 12, 2),
            DateTime(2026, 11, 30, 23, 59),
          ],
          sport: {'2026-12-02', '2026-12-05', '2026-11-30'},
        ),
        DateTime(2026, 12),
        today,
      );
      expect(month.days[4].relapses, 2);
      expect(month.cleanDays, 29);
      expect(month.sportDays, 2);
    });

    test('days before the start and in the future say nothing', () {
      final now = DateTime(2026, 10, 25, 9);
      final october = CalendarMonth.of(history(), DateTime(2026, 10), now);
      expect(october.days[18].isTracked, isFalse);
      expect(october.days[19].isTracked, isTrue);
      expect(october.days[25].isFuture, isTrue);
      // 20 to 25 October.
      expect(october.cleanDays, 6);
      expect(
        CalendarMonth.of(history(), DateTime(2026, 9), now).hasTrackedDays,
        isFalse,
      );
    });
  });

  test('a relapse added before the start moves the start', () {
    final h = history(relapses: [DateTime(2026, 10, 3, 22)]);
    expect(h.since, DateTime(2026, 10, 3));
    expect(History.empty.since, isNull);
  });

  test('sport starts with its habit, or with an older corrected day', () {
    expect(history().followsSport, isFalse);
    expect(history(sportSince: DateTime(2026, 11, 2, 8)).sportFrom, DateTime(2026, 11, 2));
    expect(
      history(sportSince: DateTime(2026, 11, 2), sport: {'2026-10-28'}).sportFrom,
      DateTime(2026, 10, 28),
    );
  });

  test('only keeps the chosen addictions', () {
    final h = history(relapses: [DateTime(2026, 12, 5)], sport: {'2026-12-02'});
    expect(h.only({}).relapses, isEmpty);
    expect(h.only({}).sportDays, hasLength(1));
    expect(h.only({'a'}).relapses, hasLength(1));
  });
}
