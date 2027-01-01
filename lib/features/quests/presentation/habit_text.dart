import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../domain/quest.dart';
import '../domain/quest_catalog.dart';

/// Short name of a habit ("Sommeil"), unless the player renamed it.
String habitName(AppLocalizations l10n, DailyQuest habit) =>
    habit.type != QuestType.custom && habit.label == QuestCatalog.of(habit.type).label
    ? l10n.questTypeLabel(habit.type.dbValue)
    : habit.label;

/// "8 verres", "7.5 h"; nothing for a yes-or-no habit.
String? habitTarget(DailyQuest habit) =>
    habit.type == QuestType.sport || QuestCatalog.inputFor(habit) == QuestInput.toggle
    ? null
    : '${formatNumber(habit.target)} ${habit.unitLabel}';
