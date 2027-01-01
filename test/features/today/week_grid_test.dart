import 'package:detox/features/addictions/domain/addiction.dart';
import 'package:detox/features/quests/domain/quest.dart';
import 'package:detox/features/today/domain/week_grid.dart';
import 'package:detox/features/tracking/domain/history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2027, 1, 2, 10);

  test('seven days of addictions and habits, today last', () {
    final grid = WeekGrid.of(
      addictions: [
        Addiction(
          id: 'a',
          userId: 'u',
          type: AddictionType.snus,
          label: 'Snus',
          unitLabel: 'sachets',
          unitCost: 0,
          baselinePerDay: 1,
          quitStartedAt: DateTime(2026, 12, 29, 20),
          streakStartedAt: DateTime(2026, 12, 31, 8),
          createdAt: DateTime(2026, 12, 30),
        ),
      ],
      relapses: [Relapse(id: 'r', addictionId: 'a', occurredAt: DateTime(2026, 12, 31, 8))],
      habits: [
        DailyQuest(
          id: 'h',
          type: QuestType.sport,
          label: 'Sport',
          unitLabel: 'min',
          target: 30,
          createdAt: DateTime(2027, 1, 1, 9),
        ),
      ],
      logs: [
        // Corrected afterwards, before the habit existed.
        QuestLog(questId: 'h', day: DateTime(2026, 12, 28), value: 30, done: true),
        QuestLog(questId: 'h', day: DateTime(2027, 1, 2), value: 30, done: true),
        QuestLog(questId: 'h', day: DateTime(2027), value: 10, done: false),
      ],
      today: today,
    );
    expect(grid.days.first, DateTime(2026, 12, 27));
    expect(grid.days.last, DateTime(2027, 1, 2));
    expect(grid.addictions.single.states, [
      DayState.untracked,
      DayState.untracked,
      DayState.clean,
      DayState.clean,
      DayState.relapse,
      DayState.clean,
      DayState.clean,
    ]);
    expect(grid.habits.single.states, [
      DayState.untracked,
      DayState.done,
      DayState.untracked,
      DayState.untracked,
      DayState.untracked,
      DayState.open,
      DayState.done,
    ]);
  });
}
