import 'dart:math' as math;

import '../../../core/utils/day.dart';
import '../../quests/domain/quest.dart';

/// What Health Connect reported for today.
class HealthReading {
  const HealthReading({this.steps, this.sleepMinutes, this.workoutMinutes});

  final int? steps;

  /// Sleep of the last night (sessions ending today).
  final int? sleepMinutes;

  /// Workouts recorded today.
  final int? workoutMinutes;
}

/// A quest value to write after a Health Connect sync.
class QuestSync {
  const QuestSync(this.questId, this.value);

  final String questId;
  final double value;

  @override
  bool operator ==(Object other) =>
      other is QuestSync && other.questId == questId && other.value == value;

  @override
  int get hashCode => Object.hash(questId, value);

  @override
  String toString() => 'QuestSync($questId, $value)';
}

/// One workout on file in Health Connect.
class Workout {
  const Workout(this.start, this.minutes);

  final DateTime start;
  final int minutes;
}

/// Under this, a recorded activity is not counted as sport.
const minSportMinutes = 10;

/// How far back sport is completed on its own.
const sportCatchUpDays = 14;

/// Values to write for today's habits: steps as they are, sleep in hours (one
/// decimal). Sport is done or not: a real workout reaches the target. A
/// synced value never lowers what the player entered by hand.
List<QuestSync> questSyncs(List<QuestProgress> today, HealthReading reading) {
  double? valueFor(DailyQuest quest) => switch (quest.type) {
    QuestType.steps => reading.steps?.toDouble(),
    QuestType.sleep =>
      reading.sleepMinutes == null ? null : (reading.sleepMinutes! / 60 * 10).round() / 10,
    QuestType.sport => switch (reading.workoutMinutes) {
      final minutes? when minutes >= minSportMinutes => math.max(
        minutes.toDouble(),
        quest.target,
      ),
      _ => null,
    },
    _ => null,
  };

  return [
    for (final p in today)
      if (valueFor(p.quest) case final value?)
        if (value > p.value) QuestSync(p.quest.id, value),
  ];
}

/// Past days with a workout and nothing noted. A day the player already
/// touched, even to untick it, is left alone.
List<DateTime> missedSportDays({
  required List<Workout> workouts,
  required DailyQuest sport,
  required Iterable<QuestLog> logs,
  required DateTime today,
}) {
  final noted = {
    for (final l in logs)
      if (l.questId == sport.id) dayKey(l.day),
  };
  final minutes = <DateTime, int>{};
  for (final w in workouts) {
    final day = dayOf(w.start);
    minutes[day] = (minutes[day] ?? 0) + w.minutes;
  }
  return [
    for (final MapEntry(key: day, value: total) in minutes.entries)
      if (total >= minSportMinutes &&
          day.isBefore(dayOf(today)) &&
          !noted.contains(dayKey(day)))
        day,
  ]..sort();
}

/// Quest types Health Connect can fill in.
const healthSyncedQuestTypes = {QuestType.steps, QuestType.sleep, QuestType.sport};

/// Window for "last night": sessions ending between 18:00 yesterday and now.
DateTime sleepWindowStart(DateTime now) {
  final local = now.toLocal();
  return DateTime(local.year, local.month, local.day - 1, 18);
}
