import 'package:flutter/foundation.dart';

import 'feed_event.dart';

/// Same list and order as the SQL check of public.feed_reactions
/// (test/sql_parity_test.dart compares them). Stored values only: the app
/// draws icons.
const feedReactionValues = <String>['👏', '🔥', '💪', '❤️', '😂'];

/// The two reactions of the app. Each one also counts the values that builds
/// before the redesign sent.
enum FeedReactionKind {
  bravo('🔥', {'🔥', '👏', '😂'}),
  support('❤️', {'❤️', '💪'});

  const FeedReactionKind(this.value, this.values);

  /// Value sent to the server.
  final String value;

  /// Values read as this reaction.
  final Set<String> values;

  static FeedReactionKind? of(String? value) =>
      FeedReactionKind.values.where((k) => k.values.contains(value)).firstOrNull;
}

/// A relapse only gets support (same rule in SQL).
List<FeedReactionKind> allowedReactions(FeedEventType type) => type == FeedEventType.relapse
    ? const [FeedReactionKind.support]
    : FeedReactionKind.values;

class FeedReaction {
  const FeedReaction({required this.eventId, required this.userId, required this.value});

  factory FeedReaction.fromJson(Map<String, dynamic> json) => FeedReaction(
    eventId: json['event_id'] as String,
    userId: json['user_id'] as String,
    value: json['emoji'] as String,
  );

  final String eventId;
  final String userId;
  final String value;
}

/// Reactions of one event: a count per kind, and the player's own one.
@immutable
class ReactionSummary {
  const ReactionSummary({this.counts = const {}, this.mine});

  static const empty = ReactionSummary();

  /// Only the kinds with at least one reaction.
  final Map<FeedReactionKind, int> counts;

  /// The stored value, to be able to take it back.
  final String? mine;

  FeedReactionKind? get mineKind => FeedReactionKind.of(mine);

  int countOf(FeedReactionKind kind) => counts[kind] ?? 0;

  /// What to send when the player taps [kind]: the server removes a value sent
  /// twice and replaces a different one.
  String valueToSend(FeedReactionKind kind) => mineKind == kind ? mine! : kind.value;

  /// What the summary becomes after that tap.
  ReactionSummary toggle(FeedReactionKind kind) {
    final next = Map<FeedReactionKind, int>.of(counts);
    void add(FeedReactionKind k, int delta) {
      final value = (next[k] ?? 0) + delta;
      if (value > 0) {
        next[k] = value;
      } else {
        next.remove(k);
      }
    }

    final previous = mineKind;
    if (previous != null) add(previous, -1);
    if (previous == kind) return ReactionSummary(counts: next);
    add(kind, 1);
    return ReactionSummary(counts: next, mine: kind.value);
  }

  @override
  bool operator ==(Object other) =>
      other is ReactionSummary && other.mine == mine && mapEquals(other.counts, counts);

  @override
  int get hashCode => Object.hash(
    mine,
    Object.hashAllUnordered(counts.entries.map((e) => Object.hash(e.key, e.value))),
  );
}

/// Groups reactions by event.
Map<String, ReactionSummary> summarizeReactions(Iterable<FeedReaction> reactions, String? me) {
  final counts = <String, Map<FeedReactionKind, int>>{};
  final mine = <String, String>{};
  for (final r in reactions) {
    final kind = FeedReactionKind.of(r.value);
    if (kind == null) continue;
    final perEvent = counts.putIfAbsent(r.eventId, () => {});
    perEvent[kind] = (perEvent[kind] ?? 0) + 1;
    if (r.userId == me) mine[r.eventId] = r.value;
  }
  return {
    for (final MapEntry(key: eventId, value: c) in counts.entries)
      eventId: ReactionSummary(counts: c, mine: mine[eventId]),
  };
}
