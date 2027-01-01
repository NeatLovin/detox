import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/quest.dart';
import '../../domain/quest_catalog.dart';

/// Daily target of a habit chosen during the onboarding, plus the name and
/// unit of a custom one. Validated by the enclosing [Form].
class HabitDraftFields extends StatefulWidget {
  const HabitDraftFields({super.key, required this.draft, required this.onChanged});

  final QuestDraft draft;
  final ValueChanged<QuestDraft> onChanged;

  @override
  State<HabitDraftFields> createState() => _HabitDraftFieldsState();
}

class _HabitDraftFieldsState extends State<HabitDraftFields> {
  late final _label = TextEditingController(text: widget.draft.label);
  late final _unit = TextEditingController(text: widget.draft.unitLabel);
  late final _target = TextEditingController(text: formatQuestValue(widget.draft.target));

  bool get _isCustom => widget.draft.type == QuestType.custom;

  @override
  void dispose() {
    _label.dispose();
    _unit.dispose();
    _target.dispose();
    super.dispose();
  }

  double? _parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  void _emit() => widget.onChanged(
    widget.draft.copyWith(
      label: _label.text,
      unitLabel: _unit.text,
      target: _parse(_target.text) ?? 0,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? required(String? v) => (v ?? '').trim().isEmpty ? l10n.commonRequired : null;
    final name = _isCustom ? l10n.questTypeLabel('other') : widget.draft.label;
    final yesNo = QuestCatalog.of(widget.draft.type).input == QuestInput.toggle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_isCustom) ...[
            TextFormField(
              controller: _label,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.habitNameField,
                hintText: l10n.onboardingCustomHabitHint,
                counterText: '',
              ),
              validator: required,
              onChanged: (_) => _emit(),
            ),
            const SizedBox(height: 12),
          ],
          if (yesNo)
            Text(l10n.habitYesNoHint, style: Theme.of(context).textTheme.bodySmall)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _target,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.habitTargetField,
                      suffixText: _isCustom ? null : widget.draft.unitLabel,
                    ),
                    validator: (v) {
                      final value = _parse(v ?? '');
                      return value == null || value <= 0 || value > 100000
                          ? l10n.commonInvalidNumber
                          : null;
                    },
                    onChanged: (_) => _emit(),
                  ),
                ),
                if (_isCustom) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unit,
                      maxLength: 20,
                      decoration: InputDecoration(
                        labelText: l10n.habitUnitField,
                        counterText: '',
                      ),
                      validator: required,
                      onChanged: (_) => _emit(),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
