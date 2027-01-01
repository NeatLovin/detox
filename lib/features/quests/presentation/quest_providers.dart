import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/day.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/utils/clock.dart';
import '../data/quest_repository.dart';
import '../domain/quest.dart';

part 'quest_providers.g.dart';

/// Days of habits loaded for the home screen (the calendar loads its own).
const questHistoryDays = 14;

@riverpod
Future<List<DailyQuest>> activeQuests(Ref ref) async {
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return const [];
  final all = await ref.watch(questRepositoryProvider).fetchMine();
  return all.where((q) => !q.isArchived).toList();
}

@riverpod
Future<List<QuestLog>> questLogs(Ref ref) async {
  final repository = ref.watch(questRepositoryProvider);
  final today = ref.watch(todayProvider);
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return const [];
  return repository.fetchLogsSince(addDays(today, -questHistoryDays));
}

/// Today's progress of every active quest.
@riverpod
Future<QuestDay> questDay(Ref ref) async {
  final today = ref.watch(todayProvider);
  final questsLoading = ref.watch(activeQuestsProvider.future);
  final logsLoading = ref.watch(questLogsProvider.future);
  final quests = await questsLoading;
  final logs = await logsLoading;
  return QuestDay([for (final q in quests) QuestProgress.of(q, logs, today)]);
}

/// The active sport habit, or null when sport is not followed.
@riverpod
Future<DailyQuest?> sportHabit(Ref ref) async {
  final quests = await ref.watch(activeQuestsProvider.future);
  return quests.where((q) => q.type == QuestType.sport).firstOrNull;
}
