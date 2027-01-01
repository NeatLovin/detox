import 'package:flutter/material.dart';

/// Small spinner sized for a button while its action runs.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CircularProgressIndicator(
      strokeWidth: 2.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
