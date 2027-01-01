import 'package:detox/features/health/domain/health_sync.dart';
import 'package:detox/features/quests/domain/quest.dart';
import 'package:flutter_test/flutter_test.dart';

DailyQuest habit(QuestType type, double target) => DailyQuest(
  id: type.name,
  type: type,
  label: type.name,
  unitLabel: 'u',
  target: target,
  createdAt: DateTime(2026, 10),
);

QuestProgress progress(QuestType type, double target, [double value = 0]) =>
    QuestProgress(quest: habit(type, target), value: value);

void main() {
  test('steps and sleep are copied, never lowered', () {
    const reading = HealthReading(steps: 5200, sleepMinutes: 455);
    expect(
      questSyncs([progress(QuestType.steps, 8000), progress(QuestType.sleep, 7.5)], reading),
      const [QuestSync('steps', 5200), QuestSync('sleep', 7.6)],
    );
    expect(questSyncs([progress(QuestType.steps, 8000, 9000)], reading), isEmpty);
  });

  test('a real workout makes sport done, whatever the target', () {
    expect(
      questSyncs([progress(QuestType.sport, 30)], const HealthReading(workoutMinutes: 12)),
      const [QuestSync('sport', 30)],
    );
    expect(
      questSyncs([progress(QuestType.sport, 30)], const HealthReading(workoutMinutes: 9)),
      isEmpty,
    );
  });

  test('missed sport days: workouts of past days with nothing noted', () {
    final days = missedSportDays(
      workouts: [
        Workout(DateTime(2026, 12, 20, 18), 45),
        // Two short ones add up.
        Workout(DateTime(2026, 12, 22, 8), 6),
        Workout(DateTime(2026, 12, 22, 19), 7),
        // Too short.
        Workout(DateTime(2026, 12, 23, 8), 5),
        // Unticked by the player.
        Workout(DateTime(2026, 12, 24, 8), 60),
        // Today is handled with the other values of the day.
        Workout(DateTime(2026, 12, 31, 8), 60),
      ],
      sport: habit(QuestType.sport, 30),
      logs: [
        QuestLog(questId: 'sport', day: DateTime(2026, 12, 24), value: 0, done: false),
        QuestLog(questId: 'steps', day: DateTime(2026, 12, 20), value: 9000, done: true),
      ],
      today: DateTime(2026, 12, 31, 20),
    );
    expect(days, [DateTime(2026, 12, 20), DateTime(2026, 12, 22)]);
  });
}
