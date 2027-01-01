import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../data/settings_repository.dart';
import '../domain/settings_rules.dart';

/// TWINT number of the developer, to copy.
Future<void> showDonationSheet(BuildContext context) => showAppSheet<void>(
  context,
  (_) => Consumer(
    builder: (context, ref, _) {
      final l10n = context.l10n;
      final text = Theme.of(context).textTheme;
      final phone = ref.watch(twintPhoneProvider).value ?? '';
      return AppSheet(
        title: l10n.donateTitle,
        children: [
          Text(l10n.donateBody, style: text.bodyMedium),
          const SizedBox(height: 20),
          Text(TwintDonation.format(phone), style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(l10n.donateSteps, style: text.bodySmall),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              await Clipboard.setData(ClipboardData(text: TwintDonation.normalize(phone)));
              navigator.pop();
              messenger.showSnackBar(SnackBar(content: Text(l10n.donateCopied)));
            },
            child: Text(l10n.donateCopy),
          ),
        ],
      );
    },
  ),
);
