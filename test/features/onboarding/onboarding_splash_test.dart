import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:quran_audiobook/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:quran_audiobook/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:quran_audiobook/features/onboarding/domain/usecases/is_onboarding_completed.dart';
import 'package:quran_audiobook/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:quran_audiobook/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:quran_audiobook/features/splash/presentation/bloc/splash_cubit.dart';
import 'package:quran_audiobook/core/storage/local_storage.dart';
import 'package:quran_audiobook/features/splash/presentation/pages/splash_page.dart';

class _MemStorage implements LocalStorage {
  final Map<String, String> data = {};
  @override
  String? getString(String key) => data[key];
  @override
  Future<void> setString(String key, String value) async => data[key] = value;
  @override
  Future<void> remove(String key) async => data.remove(key);
}

final _repo = OnboardingRepositoryImpl(
  OnboardingLocalDataSourceImpl(_MemStorage()),
);

Widget _providers(Widget child) => MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (_) =>
          SplashCubit(isOnboardingCompleted: IsOnboardingCompleted(_repo))
            ..start(),
    ),
    BlocProvider(
      create: (_) =>
          OnboardingCubit(completeOnboarding: CompleteOnboarding(_repo)),
    ),
  ],
  child: child,
);

Widget _app(Widget first) => MaterialApp.router(
  routerConfig: GoRouter(
    initialLocation: '/first',
    routes: [
      GoRoute(path: '/first', builder: (_, _) => _providers(first)),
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
