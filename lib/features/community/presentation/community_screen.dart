import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../data/community_repository.dart';
import '../domain/feed_event.dart';
import '../domain/feed_reaction.dart';
import '../domain/leaderboard.dart';
import 'community_providers.dart';
import 'widgets/feed_tile.dart';
import 'widgets/rank_table.dart';

/// Opens a player's page, or explains that it is private.
void openPlayer(BuildContext context, LeaderboardEntry entry, String? me) {
  if (entry.isPrivate && entry.userId != me) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.playerPrivate(entry.username))));
    return;
  }
  context.push(Routes.player(entry.userId));
}

/// "Groupe": the week, then what happened.
class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(leaderboardProvider);
    ref.invalidate(weekLeaderboardProvider);
    ref.invalidate(sportWeekProvider);
    ref.invalidate(communityFeedProvider);
    await ref.read(weekLeaderboardProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Something new in the feed usually means XP: the ranking follows.
    ref.listen(communityFeedProvider, (previous, next) {
      final before = previous?.value?.firstOrNull?.id;
      if (previous?.value != null && next.value != null && next.value!.firstOrNull?.id != before) {
        ref.invalidate(leaderboardProvider);
        ref.invalidate(weekLeaderboardProvider);
        ref.invalidate(sportWeekProvider);
      }
    });

    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final me = ref.watch(authStateProvider).value;
    final scope = ref.watch(selectedLeaderboardProvider);
    final isWeek = scope == LeaderboardScope.week;
    final ranking = ref.watch(isWeek ? weekLeaderboardProvider : leaderboardProvider);
    final feed = ref.watch(communityFeedProvider);
    final reactions = ref.watch(feedReactionsProvider).value ?? const {};
    final now = DateTime.now();
    final entries = {for (final e in ranking.value ?? const <LeaderboardEntry>[]) e.userId: e};

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 12, AppTheme.gutter, 32),
            children: [
              Semantics(header: true, child: Text(l10n.navGroup, style: text.headlineLarge)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _ScopeTab(
                    label: l10n.leaderboardWeekTab,
                    selected: isWeek,
                    onTap: () =>
                        ref.read(selectedLeaderboardProvider.notifier).select(LeaderboardScope.week),
                  ),
                  const SizedBox(width: 20),
                  _ScopeTab(
                    label: l10n.leaderboardAllTimeTab,
                    selected: !isWeek,
                    onTap: () => ref
                        .read(selectedLeaderboardProvider.notifier)
                        .select(LeaderboardScope.allTime),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ranking.when(
                skipLoadingOnReload: true,
                data: (list) => list.isEmpty
                    ? EmptyState(message: l10n.leaderboardEmpty)
                    : RankTable(
                        entries: list,
                        me: me,
                        sportDays: isWeek ? ref.watch(sportWeekProvider).value ?? const {} : null,
                        onTap: (entry) => openPlayer(context, entry, me),
                      ),
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(isWeek ? weekLeaderboardProvider : leaderboardProvider),
                ),
              ),
              const SizedBox(height: 28),
              Semantics(header: true, child: Text(l10n.feedTitle, style: text.titleLarge)),
              ...feed.when(
                skipLoadingOnReload: true,
                data: (all) {
                  final events = all.where((e) => e.type != FeedEventType.unknown).toList();
                  if (events.isEmpty) return [EmptyState(message: l10n.feedEmpty)];
                  return [
                    for (final event in events)
                      FeedTile(
                        key: ValueKey(event.id),
                        event: event,
                        now: now,
                        isMe: event.userId == me,
                        onTap: switch (entries[event.userId]) {
                          final entry? => () => openPlayer(context, entry, me),
                          null => null,
                        },
                        reactions: reactions[event.id] ?? ReactionSummary.empty,
                        onReact: event.userId == null || event.userId == me
                            ? null
                            : (value) => ref
                                  .read(communityRepositoryProvider)
                                  .react(eventId: event.id, value: value),
                      ),
                  ];
                },
                loading: () => const [LoadingState()],
                error: (error, _) => [
                  ErrorState(
                    error: error,
                    onRetry: () => ref.invalidate(communityFeedProvider),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeTab extends StatelessWidget {
  const _ScopeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: selected ? c.ink : Colors.transparent, width: 2),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: selected ? c.ink : c.muted,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
