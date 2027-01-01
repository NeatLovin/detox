import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/day.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../../cravings/data/craving_repository.dart';
import '../../cravings/domain/craving.dart';
import '../../cravings/presentation/craving_providers.dart';
import '../../quests/presentation/habit_actions.dart';
import '../../quests/presentation/quest_providers.dart';
import '../domain/history.dart';
import 'relapse_sheet.dart';
import 'tracking_providers.dart';

/// What happened on [day], and the way to correct it.
Future<void> showDaySheet(BuildContext context, DateTime day) async {
  final next = await showAppSheet<_Next>(context, (_) => DaySheet(day: dayOf(day)));
  if (next == null || !context.mounted) return;
  switch (next) {
    case _AddRelapse():
      await showRelapseSheet(
        context,
        day: dayOf(day) == dayOf(DateTime.now()) ? null : dayOf(day),
      );
    case _EditRelapse(:final relapse):
      await showRelapseEditSheet(context, relapse);
  }
}

sealed class _Next {}

class _AddRelapse extends _Next {}

class _EditRelapse extends _Next {
  _EditRelapse(this.relapse);

  final Relapse relapse;
}

class DaySheet extends ConsumerStatefulWidget {
  const DaySheet({super.key, required this.day});

  final DateTime day;

  @override
  ConsumerState<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<DaySheet> {
  /// Value switched but not confirmed by the server yet.
  bool? _pendingSport;
  bool _busy = false;
  String? _error;

  Future<void> _deleteCraving(String id) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(cravingRepositoryProvider).delete(id);
      if (!mounted) return;
      ref.invalidate(recentCravingsProvider);
      await ref.read(recentCravingsProvider.future);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setSport(bool done) async {
    final l10n = context.l10n;
    setState(() {
      _pendingSport = done;
      _error = null;
    });
    try {
      await setSportDay(ref, widget.day, done: done);
      if (!mounted) return;
      refreshTracking(ref);
      await ref.read(mySportProvider.future);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _pendingSport = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final key = dayKey(widget.day);
    final isToday = widget.day == ref.watch(todayProvider);
    final addictions = ref.watch(myAddictionsProvider).value ?? const <Addiction>[];
    final labels = {for (final a in addictions) a.id: a.label};
    final archived = {
      for (final a in addictions)
        if (a.isArchived) a.id,
    };
    final relapses = [
      for (final r in ref.watch(myRelapsesProvider).value ?? const <Relapse>[])
        if (dayKey(r.occurredAt) == key) r,
    ];
    final cravings = [
      for (final e in ref.watch(recentCravingsProvider).value ?? const <Craving>[])
        if (e.resisted && dayKey(e.occurredAt) == key) e,
    ];
    final sportDone = ref.watch(mySportProvider).value?.days.contains(key) ?? false;
    final followsSport = ref.watch(sportHabitProvider).value != null;
    final canRelapse = addictions.any(
      (a) => !a.isArchived && addDays(widget.day, 1).isAfter(a.quitStartedAt.toLocal()),
    );

    return AppSheet(
      title: formatDayLong(widget.day),
      children: [
        const Divider(),
        if (followsSport)
          SwitchRow(
            label: l10n.trackingSportDone,
            leading: SquareMark(color: c.sport),
            value: _pendingSport ?? sportDone,
            onChanged: _pendingSport != null ? null : _setSport,
          ),
        for (final r in relapses)
          LinkRow(
            label: l10n.dayRelapse(labels[r.addictionId] ?? '', formatTime(r.occurredAt)),
            detail: r.note,
            leading: DotMark(color: c.relapse),
            // An archived addiction is history: nothing to recompute.
            onTap: archived.contains(r.addictionId)
                ? null
                : () => Navigator.of(context).pop(_EditRelapse(r)),
          ),
        for (final e in cravings)
          LinkRow(
            label: l10n.dayCraving(labels[e.addictionId] ?? '', formatTime(e.occurredAt)),
            detail: e.trigger == CravingTrigger.other
                ? null
                : l10n.cravingTriggerLabel(e.trigger.dbValue),
            leading: DotMark(color: c.relapse, hollow: true),
            trailing: IconButton(
              tooltip: l10n.commonDelete,
              onPressed: _busy ? null : () => _deleteCraving(e.id),
              icon: const Icon(Icons.close, size: 20),
            ),
          ),
        if (!followsSport && relapses.isEmpty && cravings.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.dayEmpty),
          ),
        FormError(_error),
        if (canRelapse) ...[
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(_AddRelapse()),
            child: Text(l10n.dayAddRelapse),
          ),
        ],
        if (!isToday) ...[
          const SizedBox(height: 16),
          Text(l10n.dayNoXp, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}
