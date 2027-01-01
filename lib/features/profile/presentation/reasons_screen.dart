import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../data/motivation_repository.dart';

/// Why the player quits. Shown again when a craving is noted.
class ReasonsScreen extends ConsumerWidget {
  const ReasonsScreen({super.key});

  Future<void> _edit(BuildContext context, [Motivation? reason]) =>
      showAppSheet<void>(context, (_) => _ReasonSheet(reason: reason));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reasons = ref.watch(myMotivationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileReasons)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 32),
        children: reasons.when(
          skipLoadingOnReload: true,
          data: (list) => [
            if (list.isEmpty) EmptyState(message: l10n.reasonsEmpty),
            for (final r in list) LinkRow(label: r.text, onTap: () => _edit(context, r)),
            const SizedBox(height: 20),
            if (list.length < maxMotivations)
              OutlinedButton(
                onPressed: () => _edit(context),
                child: Text(l10n.reasonsAdd),
              ),
            const SizedBox(height: 16),
            Text(l10n.reasonsHint, style: Theme.of(context).textTheme.bodySmall),
          ],
          loading: () => const [LoadingState()],
          error: (error, _) => [
            ErrorState(error: error, onRetry: () => ref.invalidate(myMotivationsProvider)),
          ],
        ),
      ),
    );
  }
}

class _ReasonSheet extends ConsumerStatefulWidget {
  const _ReasonSheet({this.reason});

  final Motivation? reason;

  @override
  ConsumerState<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends ConsumerState<_ReasonSheet> {
  late final _text = TextEditingController(text: widget.reason?.text ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(MotivationRepository repo) action) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(motivationRepositoryProvider));
      if (!mounted) return;
      ref.invalidate(myMotivationsProvider);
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

  void _save() {
    if (_text.text.trim().isEmpty) {
      setState(() => _error = context.l10n.commonRequired);
      return;
    }
    final reason = widget.reason;
    _run((repo) => reason == null ? repo.add(_text.text) : repo.update(reason.id, _text.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = widget.reason;
    return AppSheet(
      title: reason == null ? l10n.reasonsAdd : l10n.reasonsEdit,
      children: [
        TextField(
          controller: _text,
          autofocus: reason == null,
          enabled: !_busy,
          maxLength: 140,
          maxLines: 3,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.reasonsExample),
        ),
        FormError(_error),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy ? const ButtonSpinner() : Text(l10n.commonSave),
        ),
        if (reason != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : () => _run((repo) => repo.delete(reason.id)),
            child: Text(l10n.commonDelete),
          ),
        ],
      ],
    );
  }
}
