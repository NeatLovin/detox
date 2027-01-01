import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/day.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../../shared/widgets/date_time_picker.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../data/tracking_repository.dart';
import '../domain/history.dart';
import 'tracking_providers.dart';

/// Notes a relapse, now or on a past [day].
Future<void> showRelapseSheet(BuildContext context, {DateTime? day}) =>
    showAppSheet<void>(context, (_) => RelapseSheet(day: day));

/// Corrects or removes a [relapse] already on file.
Future<void> showRelapseEditSheet(BuildContext context, Relapse relapse) =>
    showAppSheet<void>(context, (_) => RelapseSheet(relapse: relapse));

class RelapseSheet extends ConsumerStatefulWidget {
  const RelapseSheet({super.key, this.relapse, this.day});

  final Relapse? relapse;
  final DateTime? day;

  @override
  ConsumerState<RelapseSheet> createState() => _RelapseSheetState();
}

class _RelapseSheetState extends ConsumerState<RelapseSheet> {
  late final _note = TextEditingController(text: widget.relapse?.note ?? '');
  late String? _addictionId = widget.relapse?.addictionId;

  /// Null means "now".
  late DateTime? _at =
      widget.relapse?.occurredAt.toLocal() ??
      (widget.day == null
          ? null
          : DateTime(widget.day!.year, widget.day!.month, widget.day!.day, 20));

  /// Null until the player decides: follows the addiction's privacy.
  late bool? _shared = widget.relapse?.shared;
  bool _busy = false;
  String? _error;

  bool get _isEdit => widget.relapse != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime(Addiction addiction) async {
    final now = DateTime.now();
    final picked = await pickPastDateTime(
      context,
      initial: _at ?? now,
      first: addiction.quitStartedAt.toLocal(),
      last: now,
    );
    if (picked != null && mounted) setState(() => _at = picked);
  }

  Future<void> _run(Future<void> Function(TrackingRepository repo) action, String done) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(trackingRepositoryProvider));
      if (!mounted) return;
      refreshTracking(ref);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(l10n, error);
        });
      }
    }
  }

  Future<void> _save(Addiction addiction) {
    final l10n = context.l10n;
    final shared = _shared ?? !addiction.isPrivate;
    final quit = addiction.quitStartedAt;
    final picked = _at ?? DateTime.now();
    // The evening proposed for a past day can fall before the quit date.
    final at = picked.isBefore(quit) ? quit : picked;
    return _run(
      (repo) => _isEdit
          ? repo.updateRelapse(
              id: widget.relapse!.id,
              occurredAt: at,
              note: _note.text,
              shared: shared,
            )
          : repo.addRelapse(
              addictionId: addiction.id,
              occurredAt: at,
              note: _note.text,
              shared: shared,
            ),
      _isEdit ? l10n.relapseUpdated : l10n.relapseSaved,
    );
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.relapseDeleteTitle),
        content: Text(l10n.relapseDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run((repo) => repo.deleteRelapse(widget.relapse!.id), l10n.relapseDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final all = ref.watch(myAddictionsProvider).value;
    final choices = [
      for (final a in all ?? const <Addiction>[])
        if (_isEdit ? a.id == _addictionId : _canRelapseOn(a)) a,
    ];
    final selected = choices.where((a) => a.id == _addictionId).firstOrNull ?? choices.firstOrNull;
    final at = _at;

    return AppSheet(
      title: _isEdit && selected != null ? l10n.relapseEditTitle(selected.label) : l10n.noteRelapse,
      children: [
        if (all == null)
          const LoadingState()
        else if (selected == null)
          EmptyState(message: l10n.homeNoAddictions)
        else ...[
          if (!_isEdit) ...[
            Text(
              widget.day == null ? l10n.relapseIntro : l10n.relapseIntroPast,
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 18),
          ],
          if (!_isEdit && choices.length > 1) ...[
            ChoiceRow<String>(
              options: [for (final a in choices) (a.id, a.label)],
              selected: selected.id,
              onSelected: _busy ? null : (id) => setState(() => _addictionId = id),
            ),
            const SizedBox(height: 14),
          ],
          if (!_isEdit && widget.day == null) ...[
            ChoiceRow<bool>(
              options: [(true, l10n.relapseNow), (false, l10n.relapseEarlier)],
              selected: at == null,
              onSelected: _busy
                  ? null
                  : (now) => now ? setState(() => _at = null) : _pickTime(selected),
            ),
            const SizedBox(height: 8),
          ],
          if (at != null)
            LinkRow(
              label: formatDateTime(at),
              value: l10n.commonEdit,
              onTap: _busy ? null : () => _pickTime(selected),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            maxLength: 500,
            maxLines: 3,
            minLines: 1,
            enabled: !_busy,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.relapseNoteLabel,
              hintText: l10n.relapseNoteHint,
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          SwitchRow(
            label: l10n.relapseShare,
            detail: selected.isPrivate ? l10n.relapseSharePrivateHint : l10n.relapseShareHint,
            value: _shared ?? !selected.isPrivate,
            onChanged: _busy ? null : (value) => setState(() => _shared = value),
          ),
          FormError(_error),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : () => _save(selected),
            child: _busy
                ? const ButtonSpinner()
                : Text(_isEdit ? l10n.commonSave : l10n.relapseSave),
          ),
          if (_isEdit) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: _busy ? null : _delete, child: Text(l10n.relapseDelete)),
          ],
        ],
      ],
    );
  }

  /// Active, and already being quit on the chosen day.
  bool _canRelapseOn(Addiction a) {
    if (a.isArchived) return false;
    final day = widget.day;
    return day == null || addDays(day, 1).isAfter(a.quitStartedAt.toLocal());
  }
}
