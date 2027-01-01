import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/addictions/presentation/addiction_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/community/presentation/player_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/addiction_form_screen.dart';
import '../../features/profile/presentation/addictions_screen.dart';
import '../../features/profile/presentation/badges_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/habits_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/reasons_screen.dart';
import '../../features/settings/presentation/account_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../features/tracking/presentation/tracking_screen.dart';
import '../session/session_gate.dart';
import '../session/session_providers.dart';
import 'home_shell.dart';
import 'routes.dart';
import 'splash_screen.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final gate = ValueNotifier<SessionGate>(ref.read(sessionGateProvider));
  ref.listen(sessionGateProvider, (_, next) => gate.value = next);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: gate,
    redirect: (context, state) => Routes.redirect(gate.value, state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: Routes.auth, builder: (context, state) => const AuthScreen()),
      GoRoute(path: Routes.onboarding, builder: (context, state) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (context, state) => const TodayScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.tracking, builder: (context, state) => const TrackingScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.community, builder: (context, state) => const CommunityScreen()),
            ],
          ),
        ],
      ),
      // Above the tabs, each with its own way back.
      GoRoute(
        path: '/players/:id',
        builder: (context, state) => PlayerScreen(userId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.profile, builder: (context, state) => const ProfileScreen()),
      GoRoute(path: Routes.editProfile, builder: (context, state) => const EditProfileScreen()),
      GoRoute(path: Routes.addictions, builder: (context, state) => const AddictionsScreen()),
      GoRoute(path: Routes.habits, builder: (context, state) => const HabitsScreen()),
      GoRoute(path: Routes.reasons, builder: (context, state) => const ReasonsScreen()),
      GoRoute(path: Routes.badges, builder: (context, state) => const BadgesScreen()),
      GoRoute(path: Routes.account, builder: (context, state) => const AccountScreen()),
      GoRoute(path: Routes.newAddiction, builder: (context, state) => const AddictionFormScreen()),
      GoRoute(
        path: '/addictions/:id',
        builder: (context, state) => AddictionScreen(addictionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/addictions/:id/edit',
        builder: (context, state) => AddictionFormScreen(addictionId: state.pathParameters['id']),
      ),
    ],
  );

  ref.onDispose(() {
    gate.dispose();
    router.dispose();
  });
  return router;
}
