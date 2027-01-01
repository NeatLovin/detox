/// Badge keys. Must match the CHECK constraint on `badges.key`
/// (test/sql_parity_test.dart). Badges are unlocked server side only.
enum BadgeKey {
  firstPledge('first_pledge'),
  pledgeStreak7('pledge_streak_7'),
  firstResist('first_resist'),
  resist10('resist_10'),
  sosFirst('sos_first'),
  helper('helper'),
  streak7('streak_7'),
  streak30('streak_30'),
  streak90('streak_90'),
  comeback('comeback'),
  questStreak7('quest_streak_7'),
  level5('level_5'),
  level10('level_10');

  const BadgeKey(this.dbValue);

  final String dbValue;

  /// Badges of the former SOS button: kept by those who have them, no longer
  /// possible to unlock.
  static const retired = {sosFirst, helper};

  /// Badges worth listing for a player who unlocked [unlocked].
  static List<BadgeKey> shown(Iterable<UnlockedBadge> unlocked) {
    final keys = {for (final b in unlocked) b.key};
    return [
      for (final key in values)
        if (!retired.contains(key) || keys.contains(key)) key,
    ];
  }

  static BadgeKey? fromDb(String? value) {
    for (final key in values) {
      if (key.dbValue == value) return key;
    }
    return null;
  }
}

class UnlockedBadge {
  const UnlockedBadge({required this.key, required this.unlockedAt});

  final BadgeKey key;
  final DateTime unlockedAt;
}
