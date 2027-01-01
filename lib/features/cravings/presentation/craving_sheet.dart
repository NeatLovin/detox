import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../../profile/data/motivation_repository.dart';
import '../data/craving_repository.dart';
import '../domain/craving.dart';
import 'craving_providers.dart';

/// Notes a craving that was resisted. Giving in is a relapse, noted as such.
Future<void> showCravingSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const CravingSheet());

class CravingSheet extends ConsumerStatefulWidget {
  const CravingSheet({super.key});

  @override
  ConsumerState<CravingSheet> createState() => _CravingSheetState();
}

class _CravingSheetState extends ConsumerState<CravingSheet> {
  String? _addictionId;
  int _intensity = 3;
  CravingTrigger? _trigger;
  bool _busy = false;
  String? _error;

  Future<void> _save(String addictionId) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final xp = await ref
          .read(cravingRepositoryProvider)
          .log(
            CravingInput(
              addictionId: addictionId,
              intensity: _intensity,
              trigger: _trigger ?? CravingTrigger.other,
              resisted: true,
            ),
          );
      if (!mounted) return;
      ref.invalidate(recentCravingsProvider);
      ref.invalidate(playerStatsProvider);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(xp > 0 ? l10n.cravingSavedXp(xp) : l10n.cravingSaved)),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(l10n, error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final addictions = ref.watch(activeAddictionsProvider).value;
    final reasons = ref.watch(myMotivationsProvider).value ?? const <Motivation>[];
    final selected = _addictionId ?? addictions?.firstOrNull?.id;

    return AppSheet(
      title: l10n.noteCraving,
      children: [
        if (addictions == null)
          const LoadingState()
        else if (selected == null)
          EmptyState(message: l10n.homeNoAddictions)
        else ...[
          if (reasons.isNotEmpty) ...[
            Text(l10n.cravingReasons, style: text.bodySmall),
            for (final r in reasons)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(r.text, style: text.titleMedium),
              ),
            const SizedBox(height: 20),
          ],
          if (addictions.length > 1) ...[
            ChoiceRow<String>(
              options: [for (final a in addictions) (a.id, a.label)],
              selected: selected,
              onSelected: _busy ? null : (id) => setState(() => _addictionId = id),
            ),
            const SizedBox(height: 16),
          ],
          Text(l10n.cravingStrength, style: text.labelMedium?.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          ChoiceRow<int>(
            options: [
              (1, l10n.cravingLight),
              (3, l10n.cravingMedium),
              (5, l10n.cravingStrong),
            ],
            selected: _intensity,
            onSelected: _busy ? null : (value) => setState(() => _intensity = value),
          ),
          const SizedBox(height: 16),
          Text(l10n.cravingContext, style: text.labelMedium?.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final trigger in CravingTrigger.values)
                if (trigger != CravingTrigger.other)
                  Pill(
                    label: l10n.cravingTriggerLabel(trigger.dbValue),
                    selected: trigger == _trigger,
                    onTap: _busy
                        ? null
                        : () => setState(() => _trigger = trigger == _trigger ? null : trigger),
                  ),
            ],
          ),
          FormError(_error),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : () => _save(selected),
            child: _busy ? const ButtonSpinner() : Text(l10n.cravingSave),
          ),
        ],
      ],
    );
  }
}
