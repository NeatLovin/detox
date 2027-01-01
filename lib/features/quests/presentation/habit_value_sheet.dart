import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/numbers.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../data/quest_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_catalog.dart';
import 'habit_text.dart';

/// Today's value of a counted habit: glasses, hours, minutes…
Future<void> showHabitValueSheet(BuildContext context, QuestProgress progress) =>
    showAppSheet<void>(context, (_) => HabitValueSheet(progress: progress));

class HabitValueSheet extends ConsumerStatefulWidget {
  const HabitValueSheet({super.key, required this.progress});

  final QuestProgress progress;

  @override
  ConsumerState<HabitValueSheet> createState() => _HabitValueSheetState();
}

class _HabitValueSheetState extends ConsumerState<HabitValueSheet> {
  late final _value = TextEditingController(text: formatDecimalInput(widget.progress.value));
  bool _busy = false;
  String? _error;

  DailyQuest get _habit => widget.progress.quest;
  double get _step => QuestCatalog.of(_habit.type).step;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _add(double delta) {
    final next = (parseDecimal(_value.text) ?? 0) + delta;
    setState(() => _value.text = formatDecimalInput(next < 0 ? 0 : next));
  }

  Future<void> _save(double? value) async {
    final l10n = context.l10n;
    if (value == null || value > 100000) {
      setState(() => _error = l10n.commonInvalidNumber);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(questRepositoryProvider).log(_habit.id, value);
      if (!mounted) return;
      refreshTracking(ref);
      Navigator.of(context).pop();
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
    final text = Theme.of(context).textTheme;
    final target = habitTarget(_habit);
    return AppSheet(
      title: habitName(l10n, _habit),
      children: [
        if (target != null) Text(l10n.habitTargetToday(target), style: text.bodySmall),
        const SizedBox(height: 16),
        Row(
          children: [
            IconButton.outlined(
              tooltip: l10n.commonLess,
              onPressed: _busy ? null : () => _add(-_step),
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _value,
                enabled: !_busy,
                textAlign: TextAlign.center,
                style: text.headlineSmall,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
                decoration: InputDecoration(suffixText: _habit.unitLabel),
                onSubmitted: (value) => _save(parseDecimal(value)),
              ),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              tooltip: l10n.commonMore,
              onPressed: _busy ? null : () => _add(_step),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        FormError(_error),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy ? null : () => _save(parseDecimal(_value.text)),
          child: _busy ? const ButtonSpinner() : Text(l10n.commonSave),
        ),
        if (!widget.progress.done) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : () => _save(_habit.target),
            child: Text(l10n.habitReached),
          ),
        ],
      ],
    );
  }
}
