import '../../../core/utils/day.dart';

/// Must match the CHECK constraint on `daily_quests.type`.
enum QuestType {
  water('water'),
  sport('sport'),
  sleep('sleep'),
  steps('steps'),
  meditation('meditation'),
  reading('reading'),
  noScreen('no_screen'),
  custom('custom');

  const QuestType(this.dbValue);

  final String dbValue;

  static QuestType fromDb(String? value) => QuestType.values.firstWhere(
    (t) => t.dbValue == value,
    orElse: () => QuestType.custom,
  );
}

class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.type,
    required this.label,
    required this.unitLabel,
    required this.target,
    this.archivedAt,
    required this.createdAt,
  });

  factory DailyQuest.fromJson(Map<String, dynamic> json) => DailyQuest(
    id: json['id'] as String,
    type: QuestType.fromDb(json['type'] as String?),
    label: json['label'] as String,
    unitLabel: json['unit_label'] as String,
    target: (json['target'] as num).toDouble(),
    archivedAt: json['archived_at'] == null
        ? null
        : DateTime.parse(json['archived_at'] as String),
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String id;
  final QuestType type;
  final String label;
  final String unitLabel;
  final double target;
  final DateTime? archivedAt;
  final DateTime createdAt;

  bool get isArchived => archivedAt != null;
}

class QuestLog {
  const QuestLog({
    required this.questId,
    required this.day,
    required this.value,
    required this.done,
  });

  factory QuestLog.fromJson(Map<String, dynamic> json) => QuestLog(
    questId: json['quest_id'] as String,
    day: parseDay(json['day'] as String),
    value: (json['value'] as num).toDouble(),
    done: json['done'] as bool? ?? false,
  );

  final String questId;
  final DateTime day;
  final double value;
  final bool done;
}

/// Formats a quest value without a useless ".0" (7.5 h, 8 verres).
String formatQuestValue(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();

class QuestDraft {
  const QuestDraft({
    required this.type,
    required this.label,
    required this.unitLabel,
    required this.target,
  });

  final QuestType type;
  final String label;
  final String unitLabel;
  final double target;

  QuestDraft copyWith({String? label, String? unitLabel, double? target}) =>
      QuestDraft(
        type: type,
        label: label ?? this.label,
        unitLabel: unitLabel ?? this.unitLabel,
        target: target ?? this.target,
      );

  /// Same rules as the SQL CHECK constraints.
  bool get isValid =>
      label.trim().isNotEmpty &&
      label.trim().length <= 40 &&
      unitLabel.trim().isNotEmpty &&
      target > 0 &&
      target <= 100000;
}

/// Today's value of one habit.
class QuestProgress {
  const QuestProgress({required this.quest, required this.value});

  /// Reads the value of [quest] for [today] from its logs.
  factory QuestProgress.of(DailyQuest quest, Iterable<QuestLog> logs, DateTime today) {
    final key = dayKey(today);
    final log = logs.where((l) => l.questId == quest.id && dayKey(l.day) == key).firstOrNull;
    return QuestProgress(quest: quest, value: log?.value ?? 0);
  }

  final DailyQuest quest;
  final double value;

  bool get done => value >= quest.target;
}

/// Today across all active habits.
class QuestDay {
  const QuestDay(this.items);

  final List<QuestProgress> items;
}
