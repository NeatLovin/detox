import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/domain/addiction_progress.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../../addictions/presentation/addiction_text.dart';
import '../../gamification/data/engagement_repository.dart';
import '../../gamification/presentation/engagement_providers.dart';
import '../../quests/data/quest_repository.dart';
import '../../quests/domain/quest.dart';
import '../../quests/domain/quest_catalog.dart';
import '../../quests/presentation/habit_actions.dart';
import '../../quests/presentation/habit_text.dart';
import '../../quests/presentation/habit_value_sheet.dart';
import '../../quests/presentation/quest_providers.dart';
import '../../tracking/domain/history.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../../updates/presentation/update_banner.dart';
import '../domain/week_grid.dart';
import 'note_sheet.dart';
import 'week_grid_view.dart';

/// "Aujourd'hui": how long it has held, today's pledge and the last week.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    refreshTracking(ref);
    ref.invalidate(activeQuestsProvider);
    ref.invalidate(pledgedTodayProvider);
    ref.invalidate(latestReleaseProvider);
    await ref.read(activeAddictionsProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(currentProfileProvider).value;
    final addictions = ref.watch(activeAddictionsProvider);
    final habits = ref.watch(questDayProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 20),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              formatDayLong(ref.watch(todayProvider)),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: l10n.homeOpenProfile,
                          child: InkResponse(
                            radius: 28,
                            onTap: () => context.push(Routes.profile),
                            child: InitialAvatar(
                              name: profile?.username ?? '',
                              isMe: true,
                              size: 44,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const UpdateBanner(),
                    const SizedBox(height: 22),
                    addictions.when(
                      skipLoadingOnReload: true,
                      data: (list) => _Streaks(addictions: list),
                      loading: () => const LoadingState(),
                      error: (error, _) => ErrorState(
                        error: error,
                        onRetry: () => ref.invalidate(myAddictionsProvider),
                      ),
                    ),
                    // Right under the lines of the other addictions, if any.
                    if ((addictions.value?.length ?? 0) < 2) ...[
                      const SizedBox(height: 24),
                      const Divider(),
                    ],
                    const _PledgeRow(),
                    const SizedBox(height: 26),
                    if (addictions.value case final list? when habits.hasValue)
                      _Week(addictions: list, day: habits.requireValue)
                    else if (habits.hasError && !habits.isLoading)
                      ErrorState(error: habits.error!, onRetry: () => _refresh(ref)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 12),
              child: FilledButton(
                onPressed: () => showNoteSheet(context),
                child: Text(l10n.noteTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The first addiction in large, the others as lines.
class _Streaks extends ConsumerWidget {
  const _Streaks({required this.addictions});

  final List<Addiction> addictions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.colors.muted);
    if (addictions.isEmpty) {
      return EmptyState(
        message: l10n.homeNoAddictions,
        action: OutlinedButton(
          onPressed: () => context.push(Routes.newAddiction),
          child: Text(l10n.homeAddAddiction),
        ),
      );
    }
    final now = ref.watch(nowTickerProvider).value ?? DateTime.now();
    Duration clean(Addiction a) => AddictionProgress.cleanDuration(a.streakStartedAt, now);
    void open(Addiction a) => context.push(Routes.addiction(a.id));
    final main = addictions.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: () => open(main),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.homeWithoutSince(labelInSentence(main)), style: muted),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    streakText(l10n, clean(main)),
                    maxLines: 1,
                    style: text.displayLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Text(recordSentence(l10n, main, clean(main)), style: muted),
              ],
            ),
          ),
        ),
        if (addictions.length > 1) ...[
          const SizedBox(height: 16),
          const Divider(),
          for (final a in addictions.skip(1))
            LinkRow(
              label: l10n.homeWithout(labelInSentence(a)),
              value: streakText(l10n, clean(a)),
              onTap: () => open(a),
            ),
        ],
      ],
    );
  }
}

class _PledgeRow extends ConsumerStatefulWidget {
  const _PledgeRow();

  @override
  ConsumerState<_PledgeRow> createState() => _PledgeRowState();
}

class _PledgeRowState extends ConsumerState<_PledgeRow> {
  bool _busy = false;

  Future<void> _pledge() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(engagementRepositoryProvider).pledge();
      if (!mounted) return;
      ref.invalidate(pledgedTodayProvider);
      await ref.read(pledgedTodayProvider.future);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final pledged = ref.watch(pledgedTodayProvider).value;
    final done = (pledged ?? false) || _busy;
    return Semantics(
      button: !done,
      checked: done,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: InkWell(
          onTap: pledged == null || done ? null : _pledge,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    done ? l10n.pledgeDone : l10n.pledgeButton,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? c.ink : Colors.transparent,
                    border: Border.all(color: c.ink, width: 2),
                  ),
                  child: done ? Icon(Icons.check, size: 18, color: c.onInk) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Week extends ConsumerStatefulWidget {
  const _Week({required this.addictions, required this.day});

  final List<Addiction> addictions;
  final QuestDay day;

  @override
  ConsumerState<_Week> createState() => _WeekState();
}

class _WeekState extends ConsumerState<_Week> {
  /// Yes-or-no habits tapped but not confirmed by the server yet.
  final _pending = <String, bool>{};

  Future<void> _toggle(QuestProgress p) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final done = !p.done;
    setState(() => _pending[p.quest.id] = done);
    try {
      if (p.quest.type == QuestType.sport) {
        await setSportDay(ref, DateTime.now(), done: done);
      } else {
        await ref.read(questRepositoryProvider).log(p.quest.id, done ? p.quest.target : 0);
      }
      if (!mounted) return;
      refreshTracking(ref);
      await ref.read(questLogsProvider.future);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _pending.remove(p.quest.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final progress = {for (final p in widget.day.items) p.quest.id: p};
    final grid = WeekGrid.of(
      addictions: widget.addictions,
      relapses: ref.watch(myRelapsesProvider).value ?? const <Relapse>[],
      habits: [for (final p in widget.day.items) p.quest],
      logs: ref.watch(questLogsProvider).value ?? const <QuestLog>[],
      today: ref.watch(todayProvider),
    );

    WeekLine shown(WeekLine line) => switch (_pending[line.id]) {
      null => line,
      final done => WeekLine(
        id: line.id,
        states: [
          ...line.states.take(line.states.length - 1),
          done ? DayState.done : DayState.open,
        ],
      ),
    };

    WeekGridRow habitRow(WeekLine line) {
      final p = progress[line.id]!;
      final isSport = p.quest.type == QuestType.sport;
      final yesNo = isSport || QuestCatalog.inputFor(p.quest) == QuestInput.toggle;
      return WeekGridRow(
        line: shown(line),
        label: habitName(l10n, p.quest),
        doneColor: isSport ? c.sport : c.goal,
        onTap: _pending.containsKey(line.id)
            ? null
            : () => yesNo ? _toggle(p) : showHabitValueSheet(context, p),
      );
    }

    // Sport first: it is the habit the calendar follows.
    final habits = [
      ...grid.habits.where((l) => progress[l.id]!.quest.type == QuestType.sport),
      ...grid.habits.where((l) => progress[l.id]!.quest.type != QuestType.sport),
    ];
    return WeekGridView(
      days: grid.days,
      hasSport: widget.day.items.any((p) => p.quest.type == QuestType.sport),
      rows: [
        for (final (i, line) in grid.addictions.indexed)
          WeekGridRow(
            line: line,
            label: widget.addictions[i].label,
            doneColor: c.day,
            isHabit: false,
            onTap: () => context.push(Routes.addiction(line.id)),
          ),
        for (final line in habits) habitRow(line),
      ],
    );
  }
}
