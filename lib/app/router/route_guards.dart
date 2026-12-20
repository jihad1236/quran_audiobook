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
