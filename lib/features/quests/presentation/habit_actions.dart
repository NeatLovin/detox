import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/day.dart';
import '../../tracking/data/tracking_repository.dart';
import '../data/quest_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_catalog.dart';
import 'quest_providers.dart';

/// Sets sport as done or not on [day]. Sport is a yes or no: done counts as
/// the whole daily target. The habit is created the first time.
/// The caller refreshes the providers.
Future<void> setSportDay(WidgetRef ref, DateTime day, {required bool done}) async {
  final quests = ref.read(questRepositoryProvider);
  final tracking = ref.read(trackingRepositoryProvider);

  DailyQuest? sportOf(List<DailyQuest> all) =>
      all.where((q) => !q.isArchived && q.type == QuestType.sport).firstOrNull;

  var sport = sportOf(await quests.fetchMine());
  if (sport == null) {
    await quests.create(QuestCatalog.draftFor(QuestType.sport));
    sport = sportOf(await quests.fetchMine());
    if (ref.context.mounted) ref.invalidate(activeQuestsProvider);
  }
  if (sport == null) return;

  final value = done ? sport.target : 0.0;
  if (dayOf(day) == dayOf(DateTime.now())) {
    await quests.log(sport.id, value);
  } else {
    await tracking.setPastDay(sport.id, dayOf(day), value);
  }
}
