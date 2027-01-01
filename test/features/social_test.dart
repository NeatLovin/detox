import 'dart:io';

import 'package:detox/core/l10n/l10n.dart';
import 'package:detox/features/community/domain/feed_event.dart';
import 'package:detox/features/community/domain/feed_reaction.dart';
import 'package:detox/features/community/presentation/widgets/feed_tile.dart';
import 'package:detox/features/diagnostics/domain/crash_report.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  group('Reactions', () {
    const bravo = FeedReactionKind.bravo;
    const support = FeedReactionKind.support;
    FeedReaction r(String event, String user, String value) =>
        FeedReaction(eventId: event, userId: user, value: value);

    test('are grouped by event, older values included', () {
      final summary = summarizeReactions([
        r('e1', 'me', '👏'),
        r('e1', 'bob', '🔥'),
        r('e1', 'ana', '💪'),
        r('e2', 'bob', '❤️'),
        r('e2', 'ana', '?'),
      ], 'me');
      expect(summary['e1']!.counts, {bravo: 2, support: 1});
      expect(summary['e1']!.mineKind, bravo);
      expect(summary['e2']!.counts, {support: 1});
      expect(summary['e2']!.mine, isNull);
    });

    test('every stored value belongs to exactly one reaction', () {
      expect(
        [for (final k in FeedReactionKind.values) ...k.values]..sort(),
        [...feedReactionValues]..sort(),
      );
      for (final k in FeedReactionKind.values) {
        expect(k.values, contains(k.value));
      }
    });

    test('toggle adds, replaces and removes like the server', () {
      const none = ReactionSummary(counts: {bravo: 1});
      final added = none.toggle(support);
      expect(added, ReactionSummary(counts: const {bravo: 1, support: 1}, mine: support.value));
      final replaced = added.toggle(bravo);
      expect(replaced, ReactionSummary(counts: const {bravo: 2}, mine: bravo.value));
      expect(replaced.toggle(bravo), none);
    });

    test('taking back a reaction sends the value that is stored', () {
      const mine = ReactionSummary(counts: {bravo: 1}, mine: '👏');
      expect(mine.valueToSend(bravo), '👏');
      expect(mine.valueToSend(support), support.value);
      expect(ReactionSummary.empty.valueToSend(bravo), bravo.value);
    });

    test('a relapse only gets support', () {
      expect(allowedReactions(FeedEventType.relapse), [support]);
      expect(allowedReactions(FeedEventType.milestone), FeedReactionKind.values);
    });

    test('stored values match the SQL check', () {
      final sql = File('supabase/migrations/20261021140000_social.sql').readAsStringSync();
      final block = RegExp(
        r'-- @rules:feed_reactions:begin(.*?)-- @rules:feed_reactions:end',
        dotAll: true,
      ).firstMatch(sql)!.group(1)!;
      expect(
        [for (final m in RegExp("'([^']+)'").allMatches(block)) m.group(1)!],
        feedReactionValues,
      );
    });
  });

  group('Week winner in the feed', () {
    FeedEvent event(Map<String, dynamic> payload) => FeedEvent.fromJson({
      'id': 'e1',
      'user_id': 'u1',
      'type': 'week_winner',
      'payload': {'username': 'Bob', 'avatar_emoji': '🐻', ...payload},
      'created_at': '2026-10-26T00:10:00Z',
    });

    test('names the winner and the XP', () {
      final e = event({'xp': 420, 'tie': false});
      expect(e.type, FeedEventType.weekWinner);
      expect(FeedTile.textFor(l10n, e), 'termine la semaine en tête avec 420 XP');
    });

    test('says when it is a tie', () {
      expect(FeedTile.textFor(l10n, event({'xp': 300, 'tie': true})), contains('ex æquo'));
    });
  });

  group('CrashReportPolicy', () {
    test('bugs are reported', () {
      expect(CrashReportPolicy.shouldReport(StateError('Bad state')), isTrue);
      expect(CrashReportPolicy.shouldReport(const FormatException('bad json')), isTrue);
      expect(
        CrashReportPolicy.shouldReport(PostgrestException(message: 'boom', code: '42P01')),
        isTrue,
      );
    });

    test('offline moments and business answers are not', () {
      expect(CrashReportPolicy.shouldReport(const SocketException('Failed host lookup')), isFalse);
      expect(CrashReportPolicy.shouldReport(Exception('ClientException: Failed host lookup')), isFalse);
      expect(
        CrashReportPolicy.shouldReport(PostgrestException(message: 'own_event', code: 'P0001')),
        isFalse,
      );
      expect(CrashReportPolicy.shouldReport(AuthException('Invalid OTP')), isFalse);
    });

    test('stacks are trimmed to their top', () {
      final stack = StackTrace.fromString(
        List.generate(60, (i) => '#$i frame$i').join('\n'),
      );
      final trimmed = CrashReportPolicy.trimStack(stack)!;
      expect(trimmed.split('\n'), hasLength(CrashReportPolicy.maxStackLines));
      expect(trimmed, startsWith('#0 frame0'));
      expect(CrashReportPolicy.trimStack(null), isNull);
    });

    test('the same error at the same place has the same key', () {
      final stack = StackTrace.fromString('#0 a\n#1 b\n#2 c\n#3 d');
      final a = CrashReportPolicy.build(StateError('x'), stack);
      final b = CrashReportPolicy.build(StateError('x'), StackTrace.fromString('#0 a\n#1 b\n#2 c\n#9 z'));
      final c = CrashReportPolicy.build(StateError('y'), stack);
      expect(a.sessionKey, b.sessionKey);
      expect(a.sessionKey, isNot(c.sessionKey));
    });
  });
}
