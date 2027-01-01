import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/domain/addiction_progress.dart';
import '../../addictions/presentation/addiction_text.dart';
import '../../gamification/domain/badges.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../../tracking/presentation/widgets/history_view.dart';
import '../domain/player_profile.dart';
import 'community_providers.dart';

/// Everything a player shares: streaks, level, calendar and trends.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key, required this.userId});

  final String userId;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(playerProfileProvider(userId));
    ref.invalidate(playerHistoryProvider(userId));
    await ref.read(playerProfileProvider(userId).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final player = ref.watch(playerProfileProvider(userId));
    return Scaffold(
      appBar: AppBar(),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 4, AppTheme.gutter, 32),
          children: [
            player.when(
              skipLoadingOnReload: true,
              data: (p) => _Player(player: p),
              loading: () => const LoadingState(),
              error: (error, _) => errorCode(error) == 'profile_private'
                  ? EmptyState(message: l10n.playerPrivateBody)
                  : ErrorState(error: error, onRetry: () => _refresh(ref)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Player extends ConsumerWidget {
  const _Player({required this.player});

  final PlayerProfile player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final isMe = ref.watch(authStateProvider).value == player.userId;
    final now = ref.watch(nowTickerProvider).value ?? DateTime.now();
    final history = ref.watch(playerHistoryProvider(player.userId));
    Duration clean(Addiction a) => AddictionProgress.cleanDuration(a.streakStartedAt, now);
    final main = player.addictions.firstOrNull;
    const separator = Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            InitialAvatar(name: player.username, isMe: isMe, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(player.username, style: text.headlineMedium),
                  ),
                  Text(
                    l10n.playerLevel(player.level),
                    style: text.bodyMedium?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (main == null)
          Text(l10n.playerNoAddictions, style: text.bodyMedium?.copyWith(color: c.muted))
        else ...[
          Text(
            l10n.homeWithoutSince(labelInSentence(main)),
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              streakText(l10n, clean(main)),
              maxLines: 1,
              style: text.displayMedium,
            ),
          ),
          for (final a in player.addictions.skip(1))
            LinkRow(
              label: l10n.homeWithout(labelInSentence(a)),
              value: streakText(l10n, clean(a)),
            ),
        ],
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (main != null)
              _Figure(
                value: recordText(
                  l10n,
                  AddictionProgress.bestStreak(
                    bestStreakSeconds: main.bestStreakSeconds,
                    current: clean(main),
                  ),
                ),
                label: l10n.playerRecord,
              ),
            _Figure(value: formatCount(player.xp), label: l10n.playerXpTotal),
            _Figure(
              value: l10n.badgesCount(player.badges.length, BadgeKey.shown(player.badges).length),
              label: l10n.badgesTitle,
            ),
          ],
        ),
        separator,
        history.when(
          skipLoadingOnReload: true,
          data: (h) => HistoryView(history: h, today: ref.watch(todayProvider), isMine: false),
          loading: () => const LoadingState(),
          error: (error, _) => errorCode(error) == 'history_not_shared'
              ? Text(
                  l10n.playerHistoryNotShared(player.username),
                  style: text.bodyMedium?.copyWith(color: c.muted),
                )
              : ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(playerHistoryProvider(player.userId)),
                ),
        ),
        const SizedBox(height: 24),
        Text(
          isMe ? l10n.playerSharedMine : l10n.playerShared(player.username),
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
