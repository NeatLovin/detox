import '../session/session_gate.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const auth = '/auth';
  static const onboarding = '/onboarding';

  // Tabs.
  static const home = '/home';
  static const tracking = '/suivi';
  static const community = '/community';

  // Opened above the tabs.
  static String player(String userId) => '/players/$userId';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const addictions = '/profile/addictions';
  static const habits = '/profile/habits';
  static const reasons = '/profile/reasons';
  static const badges = '/profile/badges';
  static const account = '/profile/account';
  static const newAddiction = '/addictions/new';
  static String addiction(String id) => '/addictions/$id';
  static String editAddiction(String id) => '/addictions/$id/edit';

  static const _gateRoutes = {splash, auth, onboarding};

  /// Pure redirect logic, unit tested.
  static String? redirect(SessionGate gate, String location) {
    String? goTo(String target) => location == target ? null : target;
    return switch (gate) {
      SessionGate.loading || SessionGate.error => goTo(splash),
      SessionGate.signedOut => goTo(auth),
      SessionGate.needsProfile => goTo(onboarding),
      SessionGate.ready => _gateRoutes.contains(location) ? home : null,
    };
  }
}
