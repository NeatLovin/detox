import 'package:detox/core/l10n/l10n.dart';
import 'package:detox/features/community/domain/feed_event.dart';
import 'package:detox/features/community/presentation/widgets/feed_tile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  FeedEvent event(String type, Map<String, dynamic> payload) =>
      FeedEvent.fromJson({
        'id': 'e1',
        'user_id': 'u1',
        'type': type,
        'payload': {'username': 'Bob', 'avatar_emoji': '🐻', ...payload},
        'created_at': '2026-06-01T10:00:00Z',
      });

  test('shared relapse of a private addiction never shows its label', () {
    final text = FeedTile.textFor(
      l10n,
      event('relapse', {'addiction_label': 'une addiction privée'}),
    );
    expect(text, contains('une addiction privée'));
  });

  test('milestone, level up, joined', () {
    expect(
      FeedTile.textFor(
        l10n,
        event('milestone', {
          'days': 7,
          'bonus_xp': 100,
          'addiction_label': 'Snus',
        }),
      ),
      'a tenu 7 jours sans rechute (Snus)',
    );
    expect(
      FeedTile.textFor(l10n, event('level_up', {'level': 4})),
      'passe au niveau 4',
    );
    expect(
      FeedTile.textFor(l10n, event('joined', {})),
      'a rejoint le groupe',
    );
  });

  test('pledge, badge, habits and sport', () {
    expect(FeedTile.textFor(l10n, event('pledge', {})), 's’engage pour la journée');
    expect(
      FeedTile.textFor(l10n, event('badge', {'badge': 'streak_7'})),
      'a obtenu le badge « Une semaine »',
    );
    expect(event('sport_done', {}).type, FeedEventType.sportDone);
    expect(FeedTile.textFor(l10n, event('sport_done', {})), 'a fait son sport');
  });

  test('former SOS events are not shown', () {
    for (final type in ['sos', 'sos_support', 'sos_resolved']) {
      expect(event(type, {}).type, FeedEventType.unknown);
    }
  });

  test('old squad events read as unknown, not as a crash', () {
    expect(event('joined_squad', {}).type, FeedEventType.unknown);
  });

  test('unknown event types do not crash', () {
    final e = event('boss_raid', {});
    expect(e.type, FeedEventType.unknown);
    expect(FeedTile.textFor(l10n, e), isEmpty);
  });
}
