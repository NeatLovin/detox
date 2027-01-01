import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env/env.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/brand_subtitle.dart';
import '../../../shared/widgets/detox_mark.dart';
import '../../../shared/widgets/rows.dart';
import '../../auth/data/auth_repository.dart';
import '../../notifications/data/push_repository.dart';
import '../../notifications/presentation/push_service.dart';
import '../data/settings_repository.dart';
import '../domain/settings_rules.dart';

/// Email, sign out, account deletion and version.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final push = ref.read(pushRepositoryProvider);
    final auth = ref.read(authRepositoryProvider);
    setState(() => _busy = true);
    try {
      await unregisterThisDevice(push);
      await auth.signOut();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final push = ref.read(pushRepositoryProvider);
    final auth = ref.read(authRepositoryProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      // While the session is still valid, so the device stops receiving pushes.
      await unregisterThisDevice(push);
      await settings.deleteMyAccount();
      await auth.signOutLocally();
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final email = ref.watch(authRepositoryProvider).currentEmail;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 32),
        children: [
          if (email != null) LinkRow(label: l10n.accountEmail, detail: email),
          LinkRow(
            label: l10n.accountSignOut,
            onTap: _busy ? null : _signOut,
            trailing: const SizedBox.shrink(),
          ),
          LinkRow(
            label: l10n.accountDelete,
            detail: l10n.accountDeleteHint,
            danger: true,
            onTap: _busy ? null : _deleteAccount,
            trailing: const SizedBox.shrink(),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: 48),
          const Align(alignment: Alignment.centerLeft, child: DetoxMark(size: 44)),
          const SizedBox(height: 14),
          Text(
            Env.buildNumber == 0
                ? l10n.appTitle
                : l10n.accountVersion(l10n.appTitle, Env.buildNumber),
            style: text.titleSmall,
          ),
          const BrandSubtitle(),
        ],
      ),
    );
  }
}

/// Second safety net: the delete button only works once the player typed the
/// confirmation word.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    final confirmed = AccountDeletion.isConfirmed(_controller.text);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.accountDeleteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.accountDeleteBody),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.accountDeleteConfirmLabel(AccountDeletion.confirmationWord),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: error),
          onPressed: confirmed ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.accountDeleteConfirmButton),
        ),
      ],
    );
  }
}
