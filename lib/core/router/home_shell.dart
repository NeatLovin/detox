import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/gamification/domain/leveling.dart';
import '../../features/health/presentation/health_providers.dart';
import '../../features/notifications/presentation/push_service.dart';
import '../../features/profile/presentation/sharing_notice_screen.dart';
import '../../features/updates/presentation/update_banner.dart';
import '../l10n/l10n.dart';
import '../session/session_providers.dart';
import '../utils/clock.dart';
import '../utils/day.dart';
import 'tab_bar.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  void _onResume() {
    ref.invalidate(latestReleaseProvider);
    ref.invalidate(healthSyncProvider);
    // Today's pledge and habits roll over when the app comes back on a new day.
    if (ref.read(todayProvider) != dayOf(DateTime.now())) ref.invalidate(todayProvider);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Once per session: notifications, and habits read from Health Connect.
    ref.watch(pushSetupProvider);
    ref.watch(healthSyncProvider);
    // A tapped notification opens its screen.
    ref.listen(pendingNotificationRouteProvider, (_, route) {
      if (route == null) return;
      ref.read(pendingNotificationRouteProvider.notifier).set(null);
      if (context.mounted) GoRouter.of(context).go(route);
    });
    // XP is written server side: a new level can come from anywhere.
    ref.listen(playerStatsProvider, (previous, next) {
      final level = next.value?.level;
      if (level != null && isLevelUp(previousLevel: previous?.value?.level, nextLevel: level)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.levelReached(level))));
      }
    });

    final profile = ref.watch(currentProfileProvider).value;
    if (profile != null && !profile.isPrivate && profile.historyVisible == null) {
      return const SharingNoticeScreen();
    }

    final l10n = context.l10n;
    final shell = widget.shell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DetoxTabBar(
        selected: shell.currentIndex,
        onSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        tabs: [
          (TabIcon.day, l10n.navToday),
          (TabIcon.calendar, l10n.navTracking),
          (TabIcon.group, l10n.navGroup),
        ],
      ),
    );
  }
}
