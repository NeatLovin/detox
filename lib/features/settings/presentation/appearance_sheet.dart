import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/rows.dart';

/// Light, dark or like the phone. Applied at once, so the sheet stays open.
Future<void> showAppearanceSheet(BuildContext context) => showAppSheet<void>(
  context,
  (_) => Consumer(
    builder: (context, ref, _) {
      final l10n = context.l10n;
      return AppSheet(
        title: l10n.appearanceTitle,
        children: [
          ChoiceRow<ThemeMode>(
            options: [
              for (final mode in ThemeMode.values) (mode, l10n.appearanceMode(mode.name)),
            ],
            selected: ref.watch(themeModeControllerProvider),
            onSelected: (mode) => ref.read(themeModeControllerProvider.notifier).select(mode),
          ),
          const SizedBox(height: 12),
          Text(l10n.appearanceHint, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
    },
  ),
);
