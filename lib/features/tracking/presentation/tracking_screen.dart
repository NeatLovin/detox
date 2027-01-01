import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/widgets/empty_state.dart';
import 'day_sheet.dart';
import 'tracking_providers.dart';
import 'widgets/history_view.dart';

/// "Suivi": the calendar of sport and relapses, then what they tell.
class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    refreshTracking(ref);
    await ref.read(myHistoryProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(myHistoryProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 12, AppTheme.gutter, 32),
            children: [
              history.when(
                skipLoadingOnReload: true,
                data: (h) => HistoryView(
                  history: h,
                  today: ref.watch(todayProvider),
                  onDayTap: (day) => showDaySheet(context, day),
                ),
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(error: error, onRetry: () => refreshTracking(ref)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
