import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../shared/widgets/rows.dart';
import '../../domain/addiction.dart';
import '../../domain/addiction_catalog.dart';
import 'addiction_type_label.dart';

/// Every kind of addiction, as pills.
class AddictionTypePicker extends StatelessWidget {
  const AddictionTypePicker({
    super.key,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final bool Function(AddictionType type) isSelected;
  final bool Function(AddictionType type) isEnabled;
  final ValueChanged<AddictionType> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final preset in AddictionCatalog.presets)
        Pill(
          label: addictionTypeLabel(context.l10n, preset.type),
          selected: isSelected(preset.type),
          onTap: isEnabled(preset.type) ? () => onTap(preset.type) : null,
        ),
    ],
  );
}
