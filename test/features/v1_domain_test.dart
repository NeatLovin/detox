import 'package:detox/core/utils/day.dart';
import 'package:detox/features/cravings/domain/craving.dart';
import 'package:detox/features/quests/domain/quest.dart';
import 'package:detox/features/quests/domain/quest_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

DailyQuest quest({String id = 'q1', double target = 8, QuestType type = QuestType.water}) =>
    DailyQuest(
      id: id,
      type: type,
      label: 'Eau',
      unitLabel: 'verres',
      target: target,
      createdAt: DateTime(2026, 10, 1),
    );

QuestLog log(DateTime day, double value, {String id = 'q1', double target = 8}) =>
    QuestLog(questId: id, day: day, value: value, done: value >= target);

void main() {
  final today = DateTime(2026, 10, 20, 15, 30);

  group('day helpers', () {
    test('dayKey formats a Postgres date', () {
      expect(dayKey(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    });

    test('parseDay reads a Postgres date as a local day', () {
      expect(parseDay('2026-10-20'), DateTime(2026, 10, 20));
    });

    test('addDays and daysBetween ignore clock changes', () {
      // 25.10.2026 has 25 hours in Switzerland.
      expect(addDays(DateTime(2026, 10, 24), 2), DateTime(2026, 10, 26));
      expect(daysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
      expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027)), 1);
    });
  });

  group('QuestProgress', () {
    test('reads today\'s value only', () {
      final logs = [
        log(DateTime(2026, 10, 20), 5),
        log(DateTime(2026, 10, 19), 8),
        log(DateTime(2026, 10, 20), 9, id: 'other'),
      ];
      final p = QuestProgress.of(quest(), logs, today);
      expect(p.value, 5);
      expect(p.done, isFalse);
      expect(QuestProgress.of(quest(), const [], today).value, 0);
    });

    test('done at the target', () {
      final p = QuestProgress.of(quest(), [log(DateTime(2026, 10, 20), 8)], today);
      expect(p.done, isTrue);
    });
  });

  group('QuestCatalog', () {
    test('every quest type has a preset', () {
      for (final type in QuestType.values) {
        expect(QuestCatalog.of(type).type, type);
      }
    });

    test('a custom quest with target 1 is a toggle', () {
      expect(QuestCatalog.inputFor(quest(type: QuestType.custom, target: 1)), QuestInput.toggle);
      expect(QuestCatalog.inputFor(quest(type: QuestType.custom, target: 3)), QuestInput.stepper);
      expect(QuestCatalog.inputFor(quest(type: QuestType.sleep, target: 7.5)), QuestInput.number);
    });

    test('sport is done or not', () {
      expect(QuestCatalog.inputFor(quest(type: QuestType.sport, target: 30)), QuestInput.toggle);
    });

    test('unknown db values fall back safely', () {
      expect(QuestType.fromDb('nope'), QuestType.custom);
      expect(CravingTrigger.fromDb(null), CravingTrigger.other);
    });
  });
}
