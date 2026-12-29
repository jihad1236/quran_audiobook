import 'package:go_router/go_router.dart';

import 'route_names.dart';

/// First launch gate: until the walkthrough is completed every route except
/// splash/onboarding redirects to the splash (which then opens onboarding).
/// Covers web refreshes and deep links straight into the app.
String? onboardingGuard(
  GoRouterState state, {
  required bool Function() isOnboardingCompleted,
}) {
  final path = state.matchedLocation;
  if (path == RouteNames.splash || path == RouteNames.onboarding) return null;
  return isOnboardingCompleted() ? null : RouteNames.splash;
}

/// Guests may use the whole app; only the password change needs an account.
/// Signed-in users skip the auth screens.
String? authRedirect(
  String path, {
  required bool isAvailable,
  required bool isSignedIn,
}) {
  if (path == RouteNames.splash || path == RouteNames.onboarding) return null;
  final isAuthPage =
      path == RouteNames.login || path.startsWith('${RouteNames.login}/');
  if (!isAvailable) return isAuthPage ? RouteNames.home : null;
  if (isSignedIn) return isAuthPage ? RouteNames.home : null;
  // Guests have no account to change.
  return path == RouteNames.resetPassword || path == RouteNames.editProfile
      ? RouteNames.login
      : null;
}
