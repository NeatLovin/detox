import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/domain/addiction_limits.dart';
import '../../addictions/presentation/addiction_providers.dart';

class AddictionsScreen extends ConsumerWidget {
  const AddictionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final addictions = ref.watch(myAddictionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileAddictions)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 32),
        children: addictions.when(
          skipLoadingOnReload: true,
          data: (all) {
            final active = all.where((a) => !a.isArchived).toList();
            final archived = all.where((a) => a.isArchived).toList();
            final canAdd = AddictionLimits.canAddAny(AddictionLimits.activeTypes(all));
            return [
              if (active.isEmpty) EmptyState(message: l10n.homeNoAddictions),
              for (final a in active)
                LinkRow(
                  label: a.label,
                  detail: a.isPrivate ? l10n.addictionPrivate : null,
                  onTap: () => context.push(Routes.addiction(a.id)),
                ),
              const SizedBox(height: 20),
              if (canAdd)
                OutlinedButton(
                  onPressed: () => context.push(Routes.newAddiction),
                  child: Text(l10n.homeAddAddiction),
                )
              else
                Text(l10n.errorTooManyAddictions, style: Theme.of(context).textTheme.bodySmall),
              if (archived.isNotEmpty) ...[
                GroupLabel(l10n.profileArchived),
                for (final a in archived)
                  LinkRow(
                    label: a.label,
                    detail: a.archivedAt == null
                        ? null
                        : l10n.profileArchivedOn(formatDate(a.archivedAt!)),
                  ),
              ],
            ];
          },
          loading: () => const [LoadingState()],
          error: (error, _) => [
            ErrorState(error: error, onRetry: () => ref.invalidate(myAddictionsProvider)),
          ],
        ),
      ),
    );
  }
}
