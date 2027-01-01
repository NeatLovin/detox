import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../quests/domain/quest_catalog.dart';
import '../../quests/presentation/habit_text.dart';
import '../../quests/presentation/quest_form_sheet.dart';
import '../../quests/presentation/quest_providers.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final habits = ref.watch(activeQuestsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileHabits)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 32),
        children: habits.when(
          skipLoadingOnReload: true,
          data: (list) => [
            if (list.isEmpty) EmptyState(message: l10n.habitsEmpty),
            for (final h in list)
              LinkRow(
                label: habitName(l10n, h),
                value: habitTarget(h) ?? l10n.habitYesNo,
                onTap: () => showQuestFormSheet(context, quest: h),
              ),
            const SizedBox(height: 20),
            if (list.length < QuestLimits.maxActive)
              OutlinedButton(
                onPressed: () => showQuestFormSheet(context),
                child: Text(l10n.habitsAdd),
              )
            else
              Text(l10n.habitsLimit(QuestLimits.maxActive), style: text.bodySmall),
            const SizedBox(height: 16),
            Text(l10n.habitsHint, style: text.bodySmall),
          ],
          loading: () => const [LoadingState()],
          error: (error, _) => [
            ErrorState(error: error, onRetry: () => ref.invalidate(activeQuestsProvider)),
          ],
        ),
      ),
    );
  }
}
