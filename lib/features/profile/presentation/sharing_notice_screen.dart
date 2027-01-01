import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../data/profile_repository.dart';

/// Asked once, before sport days and shared relapses show on the public
/// profile: nothing is visible until the player has answered.
class SharingNoticeScreen extends ConsumerStatefulWidget {
  const SharingNoticeScreen({super.key});

  @override
  ConsumerState<SharingNoticeScreen> createState() => _SharingNoticeScreenState();
}

class _SharingNoticeScreenState extends ConsumerState<SharingNoticeScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _answer({required bool isPrivate}) async {
    final l10n = context.l10n;
    final profile = ref.read(currentProfileProvider).value;
    if (profile == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateSettings(
            userId: profile.id,
            isPrivate: isPrivate ? true : null,
            historyVisible: true,
          );
      if (mounted) ref.invalidate(currentProfileProvider);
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
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: c.muted);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 40, AppTheme.gutter, 20),
                children: [
                  Semantics(
                    header: true,
                    child: Text(l10n.noticeTitle, style: text.headlineLarge),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.noticeBody, style: muted),
                  GroupLabel(l10n.noticeVisibleTitle),
                  LinkRow(
                    label: l10n.noticeVisibleSport,
                    leading: SquareMark(color: c.sport),
                  ),
                  LinkRow(
                    label: l10n.noticeVisibleRelapses,
                    detail: l10n.noticeVisibleRelapsesHint,
                    leading: DotMark(color: c.relapse),
                  ),
                  GroupLabel(l10n.noticeHiddenTitle),
                  LinkRow(label: l10n.noticeHiddenNotes),
                  LinkRow(label: l10n.noticeHiddenAddictions),
                  LinkRow(label: l10n.noticeHiddenRelapses),
                  const SizedBox(height: 16),
                  Text(l10n.noticeLater, style: text.bodySmall),
                  FormError(_error),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 16),
              child: Column(
                children: [
                  FilledButton(
                    onPressed: _busy ? null : () => _answer(isPrivate: false),
                    child: _busy ? const ButtonSpinner() : Text(l10n.noticeKeepVisible),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _answer(isPrivate: true),
                    child: Text(l10n.noticeGoPrivate),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
