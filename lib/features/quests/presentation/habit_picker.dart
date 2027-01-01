import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/rows.dart';
import '../domain/quest.dart';
import '../domain/quest_catalog.dart';

/// Every kind of habit, as pills.
class HabitPicker extends StatelessWidget {
  const HabitPicker({
    super.key,
    required this.isSelected,
    required this.onTap,
    this.isEnabled = _always,
  });

  final bool Function(QuestType type) isSelected;
  final bool Function(QuestType type) isEnabled;
  final ValueChanged<QuestType> onTap;

  static bool _always(QuestType type) => true;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final preset in QuestCatalog.presets)
        Pill(
          label: context.l10n.questTypeLabel(preset.type.dbValue),
          selected: isSelected(preset.type),
          onTap: isEnabled(preset.type) ? () => onTap(preset.type) : null,
        ),
    ],
  );
}
