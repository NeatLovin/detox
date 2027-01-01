import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/session/session_providers.dart';
import '../../../core/utils/day.dart';
import '../../quests/data/quest_repository.dart';
import '../../quests/domain/quest.dart';
import '../../quests/presentation/quest_providers.dart';
import '../../tracking/data/tracking_repository.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../data/health_repository.dart';
import '../domain/health_sync.dart';

part 'health_providers.g.dart';

/// Health Connect state, for the profile.
class HealthState {
  const HealthState(this.availability, {this.hasAccess = false});

  final HealthAvailability availability;
  final bool hasAccess;
}

@riverpod
Future<HealthState> healthState(Ref ref) async {
  final repo = ref.watch(healthRepositoryProvider);
  final availability = await repo.availability();
  if (availability != HealthAvailability.available) return HealthState(availability);
  return HealthState(availability, hasAccess: await repo.hasAccess());
}

/// Fills steps, sleep and sport from Health Connect: today's values, and the
/// sport of the last days the app was not opened. Returns how many values
/// were written. Run by the home shell, again each time the app comes back.
///
/// Kept alive, and every dependency is read before the first await: this can
/// take seconds, and a disposed ref may no longer be used.
@Riverpod(keepAlive: true)
Future<int> healthSync(Ref ref) async {
  final health = ref.watch(healthRepositoryProvider);
  final quests = ref.watch(questRepositoryProvider);
  final tracking = ref.watch(trackingRepositoryProvider);
  final userId = await ref.watch(authStateProvider.future);
  if (userId == null) return 0;
  if (await health.availability() != HealthAvailability.available) return 0;
  if (!await health.hasAccess()) return 0;

  final now = DateTime.now();
  final followed = [
    for (final q in await quests.fetchMine())
      if (!q.isArchived && healthSyncedQuestTypes.contains(q.type)) q,
  ];
  if (followed.isEmpty) return 0;
  final logs = await quests.fetchLogsSince(addDays(dayOf(now), -sportCatchUpDays));

  var written = 0;
  final today = questSyncs(
    [for (final q in followed) QuestProgress.of(q, logs, now)],
    await health.readToday(now),
  );
  for (final s in today) {
    await quests.log(s.questId, s.value);
    written++;
  }

  final sport = followed.where((q) => q.type == QuestType.sport).firstOrNull;
  if (sport != null) {
    final missed = missedSportDays(
      workouts: await health.readWorkouts(addDays(dayOf(now), -sportCatchUpDays), dayOf(now)),
      sport: sport,
      logs: logs,
      today: now,
    );
    for (final day in missed) {
      await tracking.setPastDay(sport.id, day, sport.target);
      written++;
    }
  }

  if (written > 0 && ref.mounted) {
    ref.invalidate(questLogsProvider);
    ref.invalidate(mySportProvider);
    ref.invalidate(sportWeekProvider);
  }
  return written;
}
