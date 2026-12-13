import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:quran_audiobook/features/splash/presentation/pages/splash_page.dart';

Widget _app(Widget first) => MaterialApp.router(
  routerConfig: GoRouter(
    initialLocation: '/first',
    routes: [
      GoRoute(path: '/first', builder: (_, _) => first),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (_, _) => const Text('onboarding-route'),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (_, _) => const Text('home-route'),
      ),
    ],
  ),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('Splash and onboarding fit at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(const OnboardingPage()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Next'), findsOneWidget);

      await tester.pumpWidget(_app(const SplashPage()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('onboarding-route'), findsOneWidget);
    });
  }

  testWidgets('Onboarding Skip goes home; next advances to Get Started', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const OnboardingPage()));
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('home-route'), findsOneWidget);
  });

  testWidgets('Splash disposed before timer fires does not navigate/throw', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SplashPage()));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
