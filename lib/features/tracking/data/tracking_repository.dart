import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/utils/day.dart';
import '../domain/history.dart';

part 'tracking_repository.g.dart';

/// What another player agreed to show (player_activity RPC).
class PlayerActivity {
  const PlayerActivity({required this.relapses, required this.sportDays, this.sportSince});

  factory PlayerActivity.fromJson(Map<String, dynamic> json) => PlayerActivity(
    relapses: [
      for (final raw in (json['relapses'] as List? ?? const []))
        RelapseMark(
          trackId: (raw as Map)['addiction_id'] as String,
          at: DateTime.parse(raw['occurred_at'] as String),
        ),
    ],
    sportDays: {
      for (final day in (json['sport_days'] as List? ?? const [])) dayKey(parseDay(day as String)),
    },
    sportSince: json['sport_since'] == null
        ? null
        : DateTime.parse(json['sport_since'] as String),
  );

  final List<RelapseMark> relapses;
  final Set<String> sportDays;
  final DateTime? sportSince;
}

/// The past: relapses and habits of any day, and their corrections. Streaks
/// and records are recomputed server side.
class TrackingRepository {
  TrackingRepository(this._client);

  final SupabaseClient _client;

  /// Days of history loaded by the calendar.
  static const historyDays = 400;

  /// Own relapses, oldest first (RLS: owner only).
  Future<List<Relapse>> fetchRelapses() async {
    final rows = await _client
        .from('relapses')
        .select('id, addiction_id, occurred_at, note, shared')
        .order('occurred_at');
    return [for (final row in rows) Relapse.fromJson(row)];
  }

  /// Days on which one of [questIds] was done.
  Future<Set<String>> fetchDoneDays(List<String> questIds, DateTime since) async {
    if (questIds.isEmpty) return const {};
    final rows = await _client
        .from('quest_logs')
        .select('day')
        .inFilter('quest_id', questIds)
        .eq('done', true)
        .gte('day', dayKey(since));
    return {for (final row in rows) row['day'] as String};
  }

  Future<void> addRelapse({
    required String addictionId,
    required DateTime occurredAt,
    required String note,
    required bool shared,
  }) => _client.rpc<dynamic>(
    'add_relapse',
    params: {
      'p_addiction_id': addictionId,
      'p_occurred_at': occurredAt.toUtc().toIso8601String(),
      'p_note': note,
      'p_shared': shared,
    },
  );

  Future<void> updateRelapse({
    required String id,
    required DateTime occurredAt,
    required String note,
    required bool shared,
  }) => _client.rpc<dynamic>(
    'update_relapse',
    params: {
      'p_id': id,
      'p_occurred_at': occurredAt.toUtc().toIso8601String(),
      'p_note': note,
      'p_shared': shared,
    },
  );

  Future<void> deleteRelapse(String id) =>
      _client.rpc<dynamic>('delete_relapse', params: {'p_id': id});

  /// Sets a past day of a habit (never pays XP).
  Future<void> setPastDay(String questId, DateTime day, double value) => _client.rpc<dynamic>(
    'set_quest_day',
    params: {'p_quest_id': questId, 'p_day': dayKey(day), 'p_value': value},
  );

  /// Throws `profile_private` or `history_not_shared`.
  Future<PlayerActivity> fetchActivity(String userId) async => PlayerActivity.fromJson(
    await _client.rpc<Map<String, dynamic>>('player_activity', params: {'p_user_id': userId}),
  );

  /// Sport days of the week per player; hidden players are absent.
  Future<Map<String, int>> fetchSportWeek() async {
    final rows = await _client.rpc<List<dynamic>>('sport_week');
    return {
      for (final row in rows.cast<Map<String, dynamic>>())
        row['user_id'] as String: (row['sport_days'] as num).toInt(),
    };
  }
}

@Riverpod(keepAlive: true)
TrackingRepository trackingRepository(Ref ref) =>
    TrackingRepository(ref.watch(supabaseClientProvider));
