import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../gamification/domain/badges.dart';
import '../../gamification/presentation/engagement_providers.dart';

/// Badges obtained, then the ones left to get.
class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final badges = ref.watch(myBadgesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.badgesTitle)),
      body: badges.when(
        skipLoadingOnReload: true,
        data: (unlocked) {
          final dates = {for (final b in unlocked) b.key: b.unlockedAt};
          final shown = BadgeKey.shown(unlocked);
          final left = shown.where((k) => !dates.containsKey(k)).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 0, AppTheme.gutter, 32),
            children: [
              if (dates.isNotEmpty) GroupLabel(l10n.badgesUnlocked),
              for (final key in shown)
                if (dates[key] case final date?)
                  LinkRow(
                    label: l10n.badgeName(key.dbValue),
                    detail: l10n.badgeDescription(key.dbValue),
                    value: formatDate(date),
                  ),
              if (left.isNotEmpty) GroupLabel(l10n.badgesLeft),
              for (final key in left)
                LinkRow(
                  label: l10n.badgeName(key.dbValue),
                  detail: l10n.badgeDescription(key.dbValue),
                ),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.gutter),
          child: ErrorState(error: error, onRetry: () => ref.invalidate(myBadgesProvider)),
        ),
      ),
    );
  }
}
