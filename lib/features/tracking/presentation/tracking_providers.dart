import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/day.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/utils/clock.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../../community/presentation/community_providers.dart';
import '../../quests/data/quest_repository.dart';
import '../../quests/domain/quest.dart';
import '../../quests/presentation/quest_providers.dart';
import '../data/tracking_repository.dart';
import '../domain/history.dart';

part 'tracking_providers.g.dart';

@riverpod
Future<List<Relapse>> myRelapses(Ref ref) async {
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return const [];
  return ref.watch(trackingRepositoryProvider).fetchRelapses();
}

/// Sport days and when sport started to be followed, archived habits included.
@riverpod
Future<({Set<String> days, DateTime? since})> mySport(Ref ref) async {
  final tracking = ref.watch(trackingRepositoryProvider);
  final quests = ref.watch(questRepositoryProvider);
  final today = ref.watch(todayProvider);
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return (days: const <String>{}, since: null);
  final sport = (await quests.fetchMine()).where((q) => q.type == QuestType.sport).toList();
  final days = await tracking.fetchDoneDays(
    [for (final q in sport) q.id],
    addDays(today, -TrackingRepository.historyDays),
  );
  DateTime? since;
  for (final q in sport) {
    if (since == null || q.createdAt.isBefore(since)) since = q.createdAt;
  }
  return (days: days, since: since);
}

/// Addictions as tracks: the active ones, then the archived ones that still
/// have relapses to show.
List<Track> tracksOf(List<Addiction> addictions, Iterable<Relapse> relapses) {
  final withRelapses = {for (final r in relapses) r.addictionId};
  return [
    for (final a in [
      ...addictions.where((a) => !a.isArchived),
      ...addictions.where((a) => a.isArchived && withRelapses.contains(a.id)),
    ])
      Track(id: a.id, label: a.label, since: a.createdAt),
  ];
}

@riverpod
Future<History> myHistory(Ref ref) async {
  // Every dependency is read before the first await: a provider rebuilt in the
  // meantime may no longer use its ref.
  final addictionsLoading = ref.watch(myAddictionsProvider.future);
  final relapsesLoading = ref.watch(myRelapsesProvider.future);
  final sportLoading = ref.watch(mySportProvider.future);
  final addictions = await addictionsLoading;
  final relapses = await relapsesLoading;
  final sport = await sportLoading;
  return History(
    tracks: tracksOf(addictions, relapses),
    relapses: [
      for (final r in relapses) RelapseMark(trackId: r.addictionId, at: r.occurredAt),
    ],
    sportDays: sport.days,
    sportSince: sport.since,
  );
}

@riverpod
Future<History> playerHistory(Ref ref, String userId) async {
  final tracking = ref.watch(trackingRepositoryProvider);
  final player = await ref.watch(playerProfileProvider(userId).future);
  final activity = await tracking.fetchActivity(userId);
  return History(
    tracks: [
      for (final a in player.addictions) Track(id: a.id, label: a.label, since: a.createdAt),
    ],
    relapses: activity.relapses,
    sportDays: activity.sportDays,
    sportSince: activity.sportSince,
  );
}

@riverpod
Future<Map<String, int>> sportWeek(Ref ref) async {
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return const {};
  return ref.watch(trackingRepositoryProvider).fetchSportWeek();
}

/// After anything was noted or corrected.
void refreshTracking(WidgetRef ref) {
  ref.invalidate(myAddictionsProvider);
  ref.invalidate(myRelapsesProvider);
  ref.invalidate(mySportProvider);
  ref.invalidate(questLogsProvider);
  ref.invalidate(playerStatsProvider);
  ref.invalidate(sportWeekProvider);
}
