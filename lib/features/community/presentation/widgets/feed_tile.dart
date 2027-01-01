import 'package:flutter/material.dart';

import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../shared/widgets/marks.dart';
import '../../domain/feed_event.dart';
import '../../domain/feed_reaction.dart';

/// One thing that happened in the group, and the two ways to answer it.
class FeedTile extends StatelessWidget {
  const FeedTile({
    super.key,
    required this.event,
    required this.now,
    required this.reactions,
    this.isMe = false,
    this.onTap,
    this.onReact,
  });

  final FeedEvent event;
  final DateTime now;
  final ReactionSummary reactions;
  final bool isMe;

  /// Opens the author's page.
  final VoidCallback? onTap;

  /// Null on the player's own events (they see the counts only).
  final Future<void> Function(String value)? onReact;

  /// What follows the name of the player.
  static String textFor(AppLocalizations l10n, FeedEvent event) {
    final label = event.addictionLabel ?? '';
    return switch (event.type) {
      FeedEventType.joined => l10n.feedJoined,
      FeedEventType.milestone => l10n.feedMilestone(event.days ?? 0, label),
      FeedEventType.levelUp => l10n.feedLevelUp(event.level ?? 1),
      FeedEventType.relapse => l10n.feedRelapse(label),
      FeedEventType.pledge => l10n.feedPledge,
      FeedEventType.badge => l10n.feedBadge(l10n.badgeName(event.badge ?? '')),
      FeedEventType.questsAllDone => l10n.feedQuestsAllDone,
      FeedEventType.weekWinner =>
        event.isTie
            ? l10n.feedWeekWinnerTie(event.xp ?? 0)
            : l10n.feedWeekWinner(event.xp ?? 0),
      FeedEventType.sportDone => l10n.feedSportDone,
      FeedEventType.unknown => '',
    };
  }

  static String timeAgoText(AppLocalizations l10n, TimeAgo ago) => switch (ago.unit) {
    TimeAgoUnit.now => l10n.timeAgoNow,
    TimeAgoUnit.minutes => l10n.timeAgoMinutes(ago.value),
    TimeAgoUnit.hours => l10n.timeAgoHours(ago.value),
    TimeAgoUnit.days => l10n.timeAgoDays(ago.value),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: InitialAvatar(name: event.username, isMe: isMe),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: event.username,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: ' ${textFor(l10n, event)}'),
                      ],
                    ),
                    style: text.bodyMedium,
                  ),
                ),
                Text(
                  timeAgoText(l10n, TimeAgo.between(event.createdAt, now)),
                  style: text.bodySmall,
                ),
                _Reactions(
                  allowed: allowedReactions(event.type),
                  summary: reactions,
                  onReact: onReact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Reactions extends StatefulWidget {
  const _Reactions({required this.allowed, required this.summary, required this.onReact});

  final List<FeedReactionKind> allowed;
  final ReactionSummary summary;
  final Future<void> Function(String value)? onReact;

  @override
  State<_Reactions> createState() => _ReactionsState();
}

class _ReactionsState extends State<_Reactions> {
  /// Shown until the realtime stream confirms the tap.
  ReactionSummary? _pending;

  @override
  void didUpdateWidget(_Reactions old) {
    super.didUpdateWidget(old);
    if (old.summary != widget.summary) _pending = null;
  }

  Future<void> _tap(FeedReactionKind kind) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final current = _pending ?? widget.summary;
    setState(() => _pending = current.toggle(kind));
    try {
      await widget.onReact!(current.valueToSend(kind));
    } catch (error) {
      if (mounted) setState(() => _pending = null);
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _pending ?? widget.summary;
    final canReact = widget.onReact != null;
    final kinds = [
      for (final kind in widget.allowed)
        if (canReact || summary.countOf(kind) > 0) kind,
    ];
    if (kinds.isEmpty) return const SizedBox(height: 6);
    return Transform.translate(
      // The icons line up with the text; their tap area goes past it.
      offset: const Offset(-10, 0),
      child: Row(
        children: [
          for (final kind in kinds)
            _ReactionButton(
              kind: kind,
              count: summary.countOf(kind),
              isMine: summary.mineKind == kind,
              onTap: canReact ? () => _tap(kind) : null,
            ),
        ],
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.kind,
    required this.count,
    required this.isMine,
    this.onTap,
  });

  final FeedReactionKind kind;
  final int count;
  final bool isMine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final color = isMine ? c.ink : c.muted;
    final (icon, filled, label) = switch (kind) {
      FeedReactionKind.bravo => (
        Icons.local_fire_department_outlined,
        Icons.local_fire_department,
        l10n.reactionBravo,
      ),
      FeedReactionKind.support => (Icons.favorite_border, Icons.favorite, l10n.reactionSupport),
    };
    return Semantics(
      button: onTap != null,
      selected: isMine,
      label: count > 0 ? '$label, $count' : label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isMine ? filled : icon, size: 21, color: color),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: isMine ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
