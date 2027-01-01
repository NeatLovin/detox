import '../../../core/utils/day.dart';
import '../../addictions/domain/addiction.dart';
import '../../quests/domain/quest.dart';
import '../../tracking/domain/history.dart';

/// State of one line on one day.
enum DayState {
  /// Before the line existed.
  untracked,

  /// A day without relapse.
  clean,
  relapse,

  /// A habit reached that day.
  done,

  /// A habit not reached (yet, for today).
  open,
}

/// One line of the grid: an addiction or a habit over the last days.
class WeekLine {
  const WeekLine({required this.id, required this.states});

  final String id;

  /// Oldest day first, today last.
  final List<DayState> states;

  DayState get today => states.last;
}

/// The last seven days of every addiction and habit.
class WeekGrid {
  const WeekGrid({required this.days, required this.addictions, required this.habits});

  factory WeekGrid.of({
    required List<Addiction> addictions,
    required List<Relapse> relapses,
    required List<DailyQuest> habits,
    required List<QuestLog> logs,
    required DateTime today,
  }) {
    final last = dayOf(today);
    final days = [for (var i = length - 1; i >= 0; i--) addDays(last, -i)];
    final relapsed = {for (final r in relapses) (r.addictionId, dayKey(r.occurredAt))};
    final done = {
      for (final l in logs)
        if (l.done) (l.questId, dayKey(l.day)),
    };
    DayState addictionState(Addiction a, DateTime day) {
      if (relapsed.contains((a.id, dayKey(day)))) return DayState.relapse;
      // The quit date may be older than the day it was added to the app.
      final start = a.quitStartedAt.isBefore(a.createdAt) ? a.quitStartedAt : a.createdAt;
      return day.isBefore(dayOf(start)) ? DayState.untracked : DayState.clean;
    }

    DayState habitState(DailyQuest h, DateTime day) {
      if (done.contains((h.id, dayKey(day)))) return DayState.done;
      return day.isBefore(dayOf(h.createdAt)) ? DayState.untracked : DayState.open;
    }

    return WeekGrid(
      days: days,
      addictions: [
        for (final a in addictions)
          WeekLine(id: a.id, states: [for (final d in days) addictionState(a, d)]),
      ],
      habits: [
        for (final h in habits)
          WeekLine(id: h.id, states: [for (final d in days) habitState(h, d)]),
      ],
    );
  }

  static const length = 7;

  final List<DateTime> days;
  final List<WeekLine> addictions;
  final List<WeekLine> habits;
}
