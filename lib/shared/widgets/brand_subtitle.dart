import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';

/// "Développé par NeatLovin", shown under the Detox logo.
class BrandSubtitle extends StatelessWidget {
  const BrandSubtitle({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.brandDevelopedBy,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.muted),
  );
}
