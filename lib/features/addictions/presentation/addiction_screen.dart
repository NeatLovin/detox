import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../health_timeline/presentation/timeline_section.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../data/addiction_repository.dart';
import '../domain/addiction.dart';
import '../domain/addiction_progress.dart';
import 'addiction_providers.dart';
import 'addiction_text.dart';

/// One addiction: how long, what it saved, and what changes with time.
class AddictionScreen extends ConsumerWidget {
  const AddictionScreen({super.key, required this.addictionId});

  final String addictionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final addictions = ref.watch(myAddictionsProvider);
    final addiction = addictions.value?.where((a) => a.id == addictionId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (addiction != null && !addiction.isArchived)
            TextButton(
              onPressed: () => context.push(Routes.editAddiction(addictionId)),
              child: Text(l10n.commonEdit),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 4, AppTheme.gutter, 32),
        children: [
          if (addiction != null)
            _Details(addiction: addiction)
          else
            addictions.when(
              data: (_) => EmptyState(message: l10n.addictionNotFound),
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(myAddictionsProvider),
              ),
            ),
        ],
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.addiction});

  final Addiction addiction;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveTitle(addiction.label)),
        content: Text(l10n.archiveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(addictionRepositoryProvider).archive(addiction.id);
      if (!context.mounted) return;
      refreshTracking(ref);
      context.pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.colors.muted);
    final now = ref.watch(nowTickerProvider).value ?? DateTime.now();
    final clean = AddictionProgress.cleanDuration(addiction.streakStartedAt, now);
    final next = AddictionProgress.nextMilestone(clean);
    final saved = AddictionProgress.moneySaved(
      clean: clean,
      unitCost: addiction.unitCost,
      baselinePerDay: addiction.baselinePerDay,
    );
    final avoided = AddictionProgress.roundedUnits(
      AddictionProgress.unitsAvoided(clean: clean, baselinePerDay: addiction.baselinePerDay),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.homeWithoutSince(labelInSentence(addiction)), style: muted),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(streakText(l10n, clean), maxLines: 1, style: text.displayLarge),
        ),
        const SizedBox(height: 4),
        Text(recordSentence(l10n, addiction, clean), style: muted),
        const SizedBox(height: 20),
        const Divider(),
        if (addiction.unitCost > 0)
          LinkRow(label: l10n.addictionSaved, value: formatChf(saved)),
        if (addiction.baselinePerDay > 0)
          LinkRow(
            label: l10n.addictionAvoided,
            value: '${formatCount(avoided)} ${addiction.unitLabel}',
          ),
        if (next != null)
          LinkRow(
            label: l10n.addictionNextMilestone(next.milestone.days),
            detail: l10n.addictionMilestoneXp(next.milestone.bonusXp),
            value: timeUntil(l10n, next.remaining),
          ),
        LinkRow(
          label: l10n.addictionSince,
          value: formatDate(addiction.quitStartedAt),
        ),
        LinkRow(
          label: l10n.addictionVisibility,
          value: addiction.isPrivate ? l10n.addictionPrivate : l10n.addictionPublic,
        ),
        TimelineSection(type: addiction.type, clean: clean),
        const SizedBox(height: 28),
        if (!addiction.isArchived)
          OutlinedButton(
            onPressed: () => _archive(context, ref),
            child: Text(l10n.archiveAction),
          ),
      ],
    );
  }
}
