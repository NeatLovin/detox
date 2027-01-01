import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../health/presentation/health_providers.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../data/quest_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_catalog.dart';
import 'habit_picker.dart';
import 'quest_providers.dart';

/// Opens the habit form: a new habit when [quest] is null, else edit/archive.
Future<void> showQuestFormSheet(BuildContext context, {DailyQuest? quest}) =>
    showAppSheet<void>(context, (_) => QuestFormSheet(quest: quest));

class QuestFormSheet extends ConsumerStatefulWidget {
  const QuestFormSheet({super.key, this.quest});

  final DailyQuest? quest;

  @override
  ConsumerState<QuestFormSheet> createState() => _QuestFormSheetState();
}

class _QuestFormSheetState extends ConsumerState<QuestFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late QuestType _type = widget.quest?.type ?? QuestType.sport;
  late final _label = TextEditingController(
    text: widget.quest?.label ?? QuestCatalog.of(QuestType.sport).label,
  );
  late final _unit = TextEditingController(
    text: widget.quest?.unitLabel ?? QuestCatalog.of(QuestType.sport).unitLabel,
  );
  late final _target = TextEditingController(
    text: formatQuestValue(
      widget.quest?.target ?? QuestCatalog.of(QuestType.sport).target,
    ),
  );
  bool _busy = false;
  String? _error;

  bool get _editing => widget.quest != null;

  @override
  void dispose() {
    _label.dispose();
    _unit.dispose();
    _target.dispose();
    super.dispose();
  }

  void _pick(QuestType type) {
    final preset = QuestCatalog.of(type);
    setState(() {
      _type = type;
      _label.text = preset.label;
      _unit.text = preset.unitLabel;
      _target.text = formatQuestValue(preset.target);
    });
  }

  double? _parseTarget() =>
      double.tryParse(_target.text.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final draft = QuestDraft(
      type: _type,
      label: _label.text,
      unitLabel: _unit.text,
      target: _parseTarget()!,
    );
    try {
      final repo = ref.read(questRepositoryProvider);
      if (_editing) {
        await repo.update(widget.quest!.id, draft);
      } else {
        await repo.create(draft);
      }
      if (!mounted) return;
      ref.invalidate(activeQuestsProvider);
      ref.invalidate(mySportProvider);
      ref.invalidate(healthSyncProvider);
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

  Future<void> _archive() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(questRepositoryProvider).archive(widget.quest!.id);
      if (!mounted) return;
      ref.invalidate(activeQuestsProvider);
      ref.invalidate(mySportProvider);
      ref.invalidate(healthSyncProvider);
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

  /// Sport and "once a day" habits are done or not: no target to choose.
  bool get _isYesNo =>
      _type == QuestType.sport ||
      QuestCatalog.of(_type).input == QuestInput.toggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: AppSheet(
        title: _editing ? l10n.habitEditTitle : l10n.habitNewTitle,
        children: [
          if (!_editing) ...[
            HabitPicker(
              isSelected: (type) => type == _type,
              isEnabled: (_) => !_busy,
              onTap: _pick,
            ),
            const SizedBox(height: 18),
          ],
          TextFormField(
            controller: _label,
            enabled: !_busy,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.habitNameField, counterText: ''),
            validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
          ),
          const SizedBox(height: 14),
          if (_isYesNo)
            Text(l10n.habitYesNoHint, style: Theme.of(context).textTheme.bodySmall)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _target,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l10n.habitTargetField),
                    validator: (_) {
                      final value = _parseTarget();
                      return value == null || value <= 0 || value > 100000
                          ? l10n.commonInvalidNumber
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _unit,
                    enabled: !_busy,
                    maxLength: 20,
                    decoration: InputDecoration(labelText: l10n.habitUnitField, counterText: ''),
                    validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                  ),
                ),
              ],
            ),
          FormError(_error),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy ? const ButtonSpinner() : Text(l10n.commonSave),
          ),
          if (_editing) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : _archive,
              child: Text(l10n.habitArchive),
            ),
          ],
        ],
      ),
    );
  }
}
