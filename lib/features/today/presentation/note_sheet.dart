import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/day.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../../cravings/presentation/craving_sheet.dart';
import '../../quests/presentation/habit_actions.dart';
import '../../tracking/presentation/relapse_sheet.dart';
import '../../tracking/presentation/tracking_providers.dart';

enum _Note { relapse, craving, past }

/// The one place to note something: sport, a relapse or a craving.
Future<void> showNoteSheet(BuildContext context) async {
  final next = await showAppSheet<_Note>(context, (_) => const NoteSheet());
  if (next == null || !context.mounted) return;
  switch (next) {
    case _Note.relapse:
      await showRelapseSheet(context);
    case _Note.craving:
      await showCravingSheet(context);
    case _Note.past:
      context.go(Routes.tracking);
  }
}

class NoteSheet extends ConsumerStatefulWidget {
  const NoteSheet({super.key});

  @override
  ConsumerState<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<NoteSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _noteSport() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await setSportDay(ref, DateTime.now(), done: true);
      if (!mounted) return;
      refreshTracking(ref);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.noteSportSaved)));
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
    final sportDone =
        ref.watch(mySportProvider).value?.days.contains(dayKey(ref.watch(todayProvider))) ?? false;
    void close(_Note next) => Navigator.of(context).pop(next);
    return AppSheet(
      title: l10n.noteTitle,
      children: [
        const Divider(),
        LinkRow(
          label: l10n.noteSport,
          detail: sportDone ? l10n.noteSportAlready : l10n.noteSportHint,
          leading: SquareMark(color: c.sport, size: 20),
          onTap: _busy || sportDone ? null : _noteSport,
        ),
        LinkRow(
          label: l10n.noteRelapse,
          detail: l10n.noteRelapseHint,
          leading: DotMark(color: c.relapse, size: 20),
          onTap: _busy ? null : () => close(_Note.relapse),
        ),
        LinkRow(
          label: l10n.noteCraving,
          detail: l10n.noteCravingHint,
          leading: DotMark(color: c.relapse, size: 20, hollow: true),
          onTap: _busy ? null : () => close(_Note.craving),
        ),
        FormError(_error),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _busy ? null : () => close(_Note.past),
          child: Text(l10n.notePastDay),
        ),
      ],
    );
  }
}
