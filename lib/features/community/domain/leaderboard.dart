/// Which leaderboard the community screen shows.
enum LeaderboardScope { week, allTime }

/// One row of a leaderboard (every player, private ones included).
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.username,
    required this.level,
    required this.xp,
    this.isPrivate = false,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
    rank: (json['rank'] as num).toInt(),
    userId: json['user_id'] as String,
    username: json['username'] as String,
    level: (json['level'] as num?)?.toInt() ?? 1,
    xp: (json['xp'] as num?)?.toInt() ?? 0,
    isPrivate: json['is_private'] as bool? ?? false,
  );

  /// Shared by ties (same XP, same rank).
  final int rank;
  final String userId;
  final String username;
  final int level;
  final int xp;

  /// The detailed profile does not open for other players.
  final bool isPrivate;
}

/// Sorts by XP (then name), like the SQL functions.
List<LeaderboardEntry> sortedLeaderboard(Iterable<LeaderboardEntry> entries) => [...entries]
  ..sort((a, b) {
    final byXp = b.xp.compareTo(a.xp);
    return byXp != 0 ? byXp : a.username.toLowerCase().compareTo(b.username.toLowerCase());
  });
