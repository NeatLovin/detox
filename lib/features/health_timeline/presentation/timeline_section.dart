import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction.dart';
import '../data/health_timeline_providers.dart';
import '../domain/health_timeline.dart';

/// "dans 3 h", "dans 2 jours"… for what is coming next.
String timeUntil(AppLocalizations l10n, Duration left) {
  if (left.inDays >= 1) return l10n.timelineInDays(left.inDays);
  if (left.inHours >= 1) return l10n.timelineInHours(left.inHours);
  return l10n.timelineInMinutes(left.inMinutes < 1 ? 1 : left.inMinutes);
}

/// "20 min", "3 jours"… for a step of the list.
String afterLabel(AppLocalizations l10n, Duration after) {
  if (after.inDays >= 365) return l10n.timelineAfterYears(after.inDays ~/ 365);
  if (after.inDays >= 30) return l10n.timelineAfterMonths(after.inDays ~/ 30);
  if (after.inDays >= 7 && after.inDays % 7 == 0) return l10n.timelineAfterWeeks(after.inDays ~/ 7);
  if (after.inDays >= 1) return l10n.timelineAfterDays(after.inDays);
  if (after.inHours >= 1) return l10n.timelineAfterHours(after.inHours);
  return l10n.timelineAfterMinutes(after.inMinutes);
}

/// What changes in the body (cited source) or in the habit, step by step.
class TimelineSection extends ConsumerWidget {
  const TimelineSection({super.key, required this.type, required this.clean});

  final AddictionType type;
  final Duration clean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final timelines = ref.watch(healthTimelinesProvider).value;
    final timeline = timelines?.of(type);
    if (timelines == null || timeline == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(
          timeline.kind == TimelineKind.body
              ? l10n.timelineBodyTitle
              : l10n.timelineProgressTitle,
        ),
        if (timeline.warning case final warning?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              warning,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        for (final step in timeline.milestones)
          _Step(step: step, reached: step.after <= clean),
        const SizedBox(height: 14),
        Text(timelines.disclaimer, style: text.bodySmall),
        if (timeline.source case final source?)
          if (timeline.sourceUrl case final url?)
            InkWell(
              onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.timelineSource(source),
                  style: text.bodySmall?.copyWith(
                    color: c.ink,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            )
          else
            Text(l10n.timelineSource(source), style: text.bodySmall),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step, required this.reached});

  final HealthMilestone step;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Semantics(
      checked: reached,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: reached ? c.ink : null,
                border: reached ? null : Border.all(color: c.hollow, width: 1.5),
              ),
              child: reached ? Icon(Icons.check, size: 14, color: c.onInk) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title, style: text.titleSmall),
                  Text(step.body, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(afterLabel(l10n, step.after), style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
