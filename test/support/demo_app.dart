// The real app on demo data, for the widget tests and the README screenshots.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:detox/app.dart';
import 'package:detox/core/router/app_router.dart';
import 'package:detox/core/router/routes.dart';
import 'package:detox/core/utils/clock.dart';
import 'package:detox/core/utils/day.dart';
import 'package:detox/features/addictions/data/addiction_repository.dart';
import 'package:detox/features/addictions/domain/addiction.dart';
import 'package:detox/features/auth/data/auth_repository.dart';
import 'package:detox/features/community/data/community_repository.dart';
import 'package:detox/features/community/domain/feed_event.dart';
import 'package:detox/features/community/domain/feed_reaction.dart';
import 'package:detox/features/community/domain/leaderboard.dart';
import 'package:detox/features/community/domain/player_profile.dart';
import 'package:detox/features/cravings/data/craving_repository.dart';
import 'package:detox/features/cravings/domain/craving.dart';
import 'package:detox/features/gamification/data/engagement_repository.dart';
import 'package:detox/features/gamification/data/player_stats_repository.dart';
import 'package:detox/features/gamification/domain/badges.dart';
import 'package:detox/features/gamification/domain/player_stats.dart';
import 'package:detox/features/health/data/health_repository.dart';
import 'package:detox/features/health/presentation/health_providers.dart';
import 'package:detox/features/health_timeline/data/health_timeline_providers.dart';
import 'package:detox/features/health_timeline/domain/health_timeline.dart';
import 'package:detox/features/notifications/presentation/push_service.dart';
import 'package:detox/features/profile/data/motivation_repository.dart';
import 'package:detox/features/profile/data/profile_repository.dart';
import 'package:detox/features/profile/domain/profile.dart';
import 'package:detox/features/quests/data/quest_repository.dart';
import 'package:detox/features/quests/domain/quest.dart';
import 'package:detox/features/settings/data/settings_repository.dart';
import 'package:detox/features/tracking/data/tracking_repository.dart';
import 'package:detox/features/tracking/domain/history.dart';
import 'package:detox/features/updates/data/update_repository.dart';
import 'package:detox/features/updates/domain/app_release.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Demo world ----------------------------------------------------------------

/// Thursday 31 December 2026: a full month to look at.
final demoNow = DateTime(2026, 12, 31, 16, 30);

const me = 'me';
const maxou = 'u-max';

Profile demoProfile({bool? historyVisible = true}) => Profile(
  id: me,
  username: 'NeatLovin',
  historyVisible: historyVisible,
  createdAt: DateTime(2026, 10, 19),
);

Addiction _addiction(
  String id,
  AddictionType type,
  String label,
  String unit, {
  required double cost,
  required double perDay,
  required DateTime created,
  required DateTime streak,
  int bestDays = 0,
  String userId = me,
  bool isPrivate = false,
}) => Addiction(
  id: id,
  userId: userId,
  type: type,
  label: label,
  unitLabel: unit,
  unitCost: cost,
  baselinePerDay: perDay,
  isPrivate: isPrivate,
  quitStartedAt: created,
  streakStartedAt: streak,
  bestStreakSeconds: bestDays * 86400,
  createdAt: created,
);

final demoAddictions = [
  _addiction(
    'a-snus',
    AddictionType.snus,
    'Snus',
    'sachets',
    cost: 0.45,
    perDay: 14,
    created: DateTime(2026, 10, 19, 8),
    streak: DateTime(2026, 12, 26, 21, 15),
    bestDays: 11,
  ),
  _addiction(
    'a-vape',
    AddictionType.vape,
    'Vape',
    'sessions',
    cost: 0.3,
    perDay: 10,
    created: DateTime(2026, 11, 14, 13),
    streak: DateTime(2026, 11, 14, 13),
  ),
];

/// 21 relapses: mostly on Saturdays, mostly in the evening, fewer with time.
final demoRelapses = [
  for (final (i, (month, day, hour, minute)) in const [
    (10, 20, 22, 10),
    (10, 23, 19, 30),
    (10, 24, 23, 40),
    (10, 25, 14, 20),
    (10, 26, 9, 15),
    (10, 30, 21, 0),
    (10, 31, 2, 30),
    (11, 1, 15, 45),
    (11, 5, 20, 20),
    (11, 6, 18, 50),
    (11, 10, 13, 10),
    (11, 14, 22, 0),
    (11, 15, 16, 30),
    (11, 18, 10, 40),
    (11, 26, 12, 30),
    (11, 27, 23, 15),
    (12, 5, 22, 30),
    (12, 12, 23, 10),
    (12, 16, 21, 15),
    (12, 19, 20, 40),
    (12, 26, 21, 15),
  ].indexed)
    Relapse(
      id: 'r$i',
      addictionId: 'a-snus',
      occurredAt: DateTime(2026, month, day, hour, minute),
      note: day == 16 ? 'Après le repas' : null,
      shared: true,
    ),
];

final demoSportDays = {
  for (final d in [2, 4, 7, 9, 11, 14, 16, 18, 21, 23, 28, 30]) dayKey(DateTime(2026, 12, d)),
  for (final d in [3, 6, 10, 13, 17, 20, 24, 29]) dayKey(DateTime(2026, 11, d)),
};

DailyQuest _habit(String id, QuestType type, String label, String unit, double target) =>
    DailyQuest(
      id: id,
      type: type,
      label: label,
      unitLabel: unit,
      target: target,
      createdAt: DateTime(2026, 10, 19, 8),
    );

final demoHabits = [
  _habit('q-sleep', QuestType.sleep, 'Dormir assez', 'h', 7.5),
  _habit('q-steps', QuestType.steps, 'Marcher', 'pas', 8000),
  _habit('q-sport', QuestType.sport, 'Sport', 'min', 30),
];

final _habitLogs = [
  for (final (id, days, value) in const [
    ('q-sport', [28, 30], 30.0),
    ('q-sleep', [25, 27, 28, 30, 31], 8.0),
    ('q-steps', [28, 30], 9000.0),
  ])
    for (final d in days)
      QuestLog(questId: id, day: DateTime(2026, 12, d), value: value, done: true),
  QuestLog(questId: 'q-steps', day: DateTime(2026, 12, 31), value: 5200, done: false),
];

LeaderboardEntry _entry(
  int rank,
  String id,
  String name,
  int level,
  int xp, {
  bool isPrivate = false,
}) => LeaderboardEntry(
  rank: rank,
  userId: id,
  username: name,
  level: level,
  xp: xp,
  isPrivate: isPrivate,
);

final _allTime = [
  _entry(1, maxou, 'Maxou', 8, 3480),
  _entry(2, me, 'NeatLovin', 7, 2340),
  _entry(3, 'u-yanis', 'Yanis', 6, 1915),
  _entry(4, 'u-lina', 'Lina', 5, 1460, isPrivate: true),
];
final _week = [
  _entry(1, maxou, 'Maxou', 8, 145),
  _entry(2, me, 'NeatLovin', 7, 120),
  _entry(3, 'u-yanis', 'Yanis', 6, 65),
  _entry(4, 'u-lina', 'Lina', 5, 40, isPrivate: true),
];

/// The feed shows times relative to the real clock.
final _clock = DateTime.now();
final _feed = [
  for (final (i, (user, name, type, payload, ago)) in <(
    String,
    String,
    FeedEventType,
    Map<String, dynamic>,
    Duration,
  )>[
    (maxou, 'Maxou', FeedEventType.sportDone, {}, const Duration(minutes: 20)),
    (
      'u-yanis',
      'Yanis',
      FeedEventType.relapse,
      {'addiction_label': 'Clope'},
      const Duration(hours: 17),
    ),
    (
      me,
      'NeatLovin',
      FeedEventType.milestone,
      {'addiction_label': 'Snus', 'days': 3},
      const Duration(days: 2),
    ),
    (maxou, 'Maxou', FeedEventType.badge, {'badge': 'quest_streak_7'}, const Duration(days: 3)),
  ].indexed)
    FeedEvent(
      id: 'f$i',
      userId: user,
      type: type,
      payload: {'username': name, ...payload},
      createdAt: _clock.subtract(ago),
    ),
];

final _reactions = [
  for (final (event, user, kind) in const [
    ('f0', me, FeedReactionKind.bravo),
    ('f0', 'u-yanis', FeedReactionKind.bravo),
    ('f1', me, FeedReactionKind.support),
    ('f1', maxou, FeedReactionKind.support),
    ('f2', maxou, FeedReactionKind.bravo),
  ])
    FeedReaction(eventId: event, userId: user, value: kind.value),
];

UnlockedBadge _badge(BadgeKey key, int daysAgo) =>
    UnlockedBadge(key: key, unlockedAt: addDays(demoNow, -daysAgo));

final _maxou = PlayerProfile(
  userId: maxou,
  username: 'Maxou',
  isPrivate: false,
  joinedAt: DateTime(2026, 10, 21),
  level: 8,
  xp: 3480,
  badges: [for (final key in BadgeKey.values.take(3)) _badge(key, 20)],
  addictions: [
    _addiction(
      'm-cig',
      AddictionType.cigarette,
      'Clope',
      'cigarettes',
      cost: 0.5,
      perDay: 15,
      created: DateTime(2026, 10, 21, 9),
      streak: DateTime(2026, 12, 20, 20, 10),
      bestDays: 16,
      userId: maxou,
    ),
  ],
);

final _maxouActivity = PlayerActivity(
  relapses: [
    for (final (month, day, hour) in const [
      (10, 22, 21),
      (10, 24, 14),
      (10, 29, 19),
      (11, 5, 8),
      (11, 12, 23),
      (11, 27, 20),
      (11, 28, 13),
      (12, 3, 22),
      (12, 10, 20),
      (12, 11, 9),
      (12, 20, 20),
    ])
      RelapseMark(trackId: 'm-cig', at: DateTime(2026, month, day, hour, 10)),
  ],
  sportDays: {
    for (final d in [1, 6, 8, 13, 15, 20, 22, 27, 29, 31]) dayKey(DateTime(2026, 12, d)),
  },
  sportSince: DateTime(2026, 10, 21, 9),
);

// Fake repositories: what the screens read; anything else throws. ------------

class _FakeAuth implements AuthRepository {
  _FakeAuth({required this.signedIn});

  final bool signedIn;

  @override
  String? get currentUserId => signedIn ? me : null;
  @override
  String? get currentEmail => 'neatlovin@example.com';
  @override
  Stream<String?> watchUserId() => Stream.value(signedIn ? me : null);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProfiles implements ProfileRepository {
  FakeProfiles({this.profile});

  Profile? profile;

  @override
  Future<Profile?> fetchProfile(String userId) async => profile;
  @override
  Future<bool> isUsernameAvailable(String username) async => true;
  @override
  Future<Profile> updateSettings({
    required String userId,
    bool? isPrivate,
    bool? historyVisible,
    bool? notifyReminders,
  }) async => profile = profile!.copyWith(
    isPrivate: isPrivate ?? profile!.isPrivate,
    historyVisible: historyVisible ?? profile!.historyVisible,
    notifyReminders: notifyReminders ?? profile!.notifyReminders,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStats implements PlayerStatsRepository {
  @override
  Stream<PlayerStats> watch(String userId) =>
      Stream.value(PlayerStats(userId: userId, xp: 2340, level: 7));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAddictions implements AddictionRepository {
  _FakeAddictions(this.addictions);

  final List<Addiction> addictions;

  @override
  Future<List<Addiction>> fetchMine() async => addictions;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCommunity implements CommunityRepository {
  @override
  Future<List<LeaderboardEntry>> fetchLeaderboard() async => _allTime;
  @override
  Future<List<LeaderboardEntry>> fetchWeekLeaderboard() async => _week;
  @override
  Future<PlayerProfile> fetchPlayer(String userId) async => _maxou;
  @override
  Stream<List<FeedEvent>> watchFeed({int limit = 50}) => Stream.value(_feed);
  @override
  Stream<List<FeedReaction>> watchReactions({int limit = 1000}) => Stream.value(_reactions);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQuests implements QuestRepository {
  _FakeQuests(this.habits);

  final List<DailyQuest> habits;
  final _logs = [..._habitLogs];

  @override
  Future<List<DailyQuest>> fetchMine() async => habits;
  @override
  Future<List<QuestLog>> fetchLogsSince(DateTime since) async => [..._logs];
  @override
  Future<QuestLog> log(String questId, double value, {DateTime? day}) async {
    final target = habits.firstWhere((h) => h.id == questId).target;
    final log = QuestLog(
      questId: questId,
      day: dayOf(demoNow),
      value: value,
      done: value >= target,
    );
    _logs
      ..removeWhere((l) => l.questId == questId && l.day == log.day)
      ..add(log);
    return log;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTracking implements TrackingRepository {
  /// Relapses noted through the app: addiction, moment, shared.
  final added = <(String, DateTime, bool)>[];

  @override
  Future<List<Relapse>> fetchRelapses() async => demoRelapses;
  @override
  Future<Set<String>> fetchDoneDays(List<String> questIds, DateTime since) async =>
      questIds.isEmpty ? const {} : demoSportDays;
  @override
  Future<PlayerActivity> fetchActivity(String userId) async => _maxouActivity;
  @override
  Future<Map<String, int>> fetchSportWeek() async => const {maxou: 2, me: 2, 'u-yanis': 1};
  @override
  Future<void> addRelapse({
    required String addictionId,
    required DateTime occurredAt,
    required String note,
    required bool shared,
  }) async => added.add((addictionId, occurredAt, shared));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEngagement implements EngagementRepository {
  @override
  Future<bool> hasPledgedOn(DateTime day) async => true;
  @override
  Future<List<UnlockedBadge>> fetchBadges(String userId) async => [
    for (final (i, key) in [
      BadgeKey.firstPledge,
      BadgeKey.pledgeStreak7,
      BadgeKey.firstResist,
      BadgeKey.streak7,
      BadgeKey.streak30,
      BadgeKey.questStreak7,
      BadgeKey.level5,
    ].indexed)
      _badge(key, 60 - 7 * i),
  ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMotivations implements MotivationRepository {
  @override
  Future<List<Motivation>> fetchMine() async => const [
    Motivation(id: 'm1', text: 'Retrouver mon souffle au foot'),
    Motivation(id: 'm2', text: 'Économiser pour le voyage au Japon'),
  ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCravings implements CravingRepository {
  @override
  Future<List<Craving>> fetchRecent({int limit = 50}) async => [
    Craving(
      id: 'c1',
      addictionId: 'a-snus',
      occurredAt: DateTime(2026, 12, 16, 12, 40),
      intensity: 3,
      trigger: CravingTrigger.afterMeal,
      resisted: true,
      viaSos: false,
      xpAwarded: 10,
    ),
  ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUpdates implements UpdateRepository {
  @override
  Future<AppRelease?> fetchLatest() async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettings implements SettingsRepository {
  @override
  Future<String?> fetchTwintPhone() async => '0791234567';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Harness --------------------------------------------------------------------

late HealthTimelines _timelines;

Future<void> _loadFont(String family, Iterable<File> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

/// Dates, the font of the app and bundled content. [iconsFont] is the path of
/// MaterialIcons-Regular.otf, only needed for pictures.
Future<void> setUpDemo({String? iconsFont}) async {
  await initializeDateFormatting('fr_CH');
  await _loadFont(
    'HankenGrotesk',
    Directory('assets/fonts').listSync().whereType<File>().where((f) => f.path.endsWith('.ttf')),
  );
  if (iconsFont != null) await _loadFont('MaterialIcons', [File(iconsFont)]);
  _timelines = HealthTimelines.fromJson(
    jsonDecode(File(healthTimelineAsset).readAsStringSync()) as Map<String, dynamic>,
  );
}

/// Starts the app on [route], signed in unless told otherwise.
Future<ProviderContainer> pumpDemo(
  WidgetTester tester, {
  String? route,
  bool dark = false,
  bool signedIn = true,
  FakeProfiles? profiles,
  FakeTracking? tracking,
  List<Addiction>? addictions,
  List<DailyQuest>? habits,
  Key? key,
}) async {
  SharedPreferences.setMockInitialValues({'theme_mode': dark ? 'dark' : 'light'});
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuth(signedIn: signedIn)),
      profileRepositoryProvider.overrideWithValue(
        profiles ?? FakeProfiles(profile: demoProfile()),
      ),
      playerStatsRepositoryProvider.overrideWithValue(_FakeStats()),
      addictionRepositoryProvider.overrideWithValue(_FakeAddictions(addictions ?? demoAddictions)),
      communityRepositoryProvider.overrideWithValue(_FakeCommunity()),
      questRepositoryProvider.overrideWithValue(_FakeQuests(habits ?? demoHabits)),
      trackingRepositoryProvider.overrideWithValue(tracking ?? FakeTracking()),
      engagementRepositoryProvider.overrideWithValue(_FakeEngagement()),
      motivationRepositoryProvider.overrideWithValue(_FakeMotivations()),
      cravingRepositoryProvider.overrideWithValue(_FakeCravings()),
      updateRepositoryProvider.overrideWithValue(_FakeUpdates()),
      settingsRepositoryProvider.overrideWithValue(_FakeSettings()),
      pushSetupProvider.overrideWith((ref) async {}),
      todayProvider.overrideWith((ref) => dayOf(demoNow)),
      nowTickerProvider.overrideWith((ref) => Stream.value(demoNow)),
      healthTimelinesProvider.overrideWith((ref) async => _timelines),
      healthStateProvider.overrideWith(
        (ref) async => const HealthState(HealthAvailability.available, hasAccess: true),
      ),
      healthSyncProvider.overrideWith((ref) async => 0),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: UncontrolledProviderScope(container: container, child: const DetoxApp()),
    ),
  );
  await settle(tester);
  if (route != null) {
    final router = container.read(appRouterProvider);
    const tabs = {Routes.home, Routes.tracking, Routes.community};
    // Pages open above the tabs, with a way back.
    tabs.contains(route) ? router.go(route) : unawaited(router.push(route));
    await settle(tester);
  }
  return container;
}

/// Lets futures resolve and animations end (spinners never "settle").
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Unmounts the app so that no timer outlives the test.
Future<void> closeDemo(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}
