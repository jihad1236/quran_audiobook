import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/bloc/home_cubit.dart';
import '../di/injection_container.dart';

import '../../features/audio_player/presentation/pages/audio_player_page.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_form_cubit.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/bookmarks/presentation/pages/bookmarks_page.dart';
import '../../features/downloads/presentation/pages/downloads_page.dart';
import '../../features/profile/presentation/bloc/edit_profile_cubit.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/explore/presentation/bloc/asma_cubit.dart';
import '../../features/explore/presentation/bloc/dua_cubit.dart';
import '../../features/explore/presentation/bloc/hadith_cubit.dart';
import '../../features/explore/presentation/bloc/hub/random_ayah_cubit.dart';
import '../../features/explore/presentation/bloc/prayer/prayer_cubit.dart';
import '../../features/explore/presentation/bloc/ramadan/ramadan_cubit.dart';
import '../../features/explore/presentation/bloc/zakat/zakat_cubit.dart';
import '../../features/explore/presentation/pages/dashboard_tool_page.dart';
import '../../features/explore/presentation/pages/ramadan_here_page.dart';
import '../../features/explore/presentation/pages/duas_page.dart';
import '../../features/explore/presentation/pages/explore_hub_page.dart';
import '../../features/explore/presentation/pages/hadith_page.dart';
import '../../features/quran/presentation/bloc/surah_lookup.dart';
import '../../features/explore/presentation/pages/names_page.dart';
import '../../features/explore/presentation/pages/prayer_page.dart';
import '../../features/explore/presentation/pages/zakat_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/memorization/presentation/pages/memorization_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/progress/presentation/pages/pages_progress_page.dart';
import '../../features/quran/domain/entities/surah_entity.dart';
import '../../features/quran/presentation/pages/quran_library_page.dart';
import '../../features/search/presentation/bloc/search/search_bloc.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/settings/presentation/pages/privacy_policy_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/surah/presentation/bloc/ayat_insights_cubit.dart';
import '../../features/surah/presentation/bloc/surah_reader_cubit.dart';
import '../../features/surah/presentation/pages/surah_reader_page.dart';
import '../shell/app_shell.dart';
import '../../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../features/splash/presentation/bloc/splash_cubit.dart';
import 'app_transitions.dart';
import 'route_guards.dart';
import 'route_names.dart';
import '../../core/location/device_location.dart';
import 'router_refresh.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

GoRouter createAppRouter({
  required bool Function() isOnboardingCompleted,
  required AuthRepository auth,
}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: RouteNames.splash,
  refreshListenable: RouterRefresh(auth.userChanges()),
  redirect: (_, state) =>
      onboardingGuard(state, isOnboardingCompleted: isOnboardingCompleted) ??
      authRedirect(
        state.matchedLocation,
        isAvailable: auth.isAvailable,
        isSignedIn: auth.currentUser != null,
      ),
  routes: [
    GoRoute(
      path: RouteNames.splash,
      pageBuilder: (_, state) => fadePage(
        state,
        BlocProvider(
          create: (_) => sl<SplashCubit>()..start(),
          child: const SplashPage(),
        ),
      ),
    ),
    GoRoute(
      path: RouteNames.onboarding,
      pageBuilder: (_, state) => fadePage(
        state,
        BlocProvider(
          create: (_) => sl<OnboardingCubit>(),
          child: const OnboardingPage(),
        ),
      ),
    ),
    GoRoute(
      path: RouteNames.login,
      builder: (_, _) => _authForm(const LoginPage()),
      routes: [
        GoRoute(
          path: 'signup',
          builder: (_, _) => _authForm(const SignupPage()),
        ),
        GoRoute(
          path: 'forgot-password',
          builder: (_, _) => _authForm(const ForgotPasswordPage()),
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.resetPassword,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => _authForm(const ResetPasswordPage()),
    ),
    GoRoute(
      path: RouteNames.editProfile,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => EditProfileCubit(sl<AuthRepository>())..load(),
        child: const EditProfilePage(),
      ),
    ),
    StatefulShellRoute(
      builder: (_, _, shell) => AppShell(navigationShell: shell),
      navigatorContainerBuilder: (_, shell, children) =>
          AnimatedBranchContainer(
            currentIndex: shell.currentIndex,
            children: children,
          ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.home,
              builder: (_, _) => BlocProvider(
                create: (_) => sl<HomeCubit>(),
                child: const HomePage(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.quran,
              builder: (_, _) => const QuranLibraryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.bookmarks,
              builder: (_, _) => const BookmarksPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.explore,
              builder: (_, _) => BlocProvider(
                create: (_) => sl<RandomAyahCubit>(),
                child: const ExploreHubPage(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.profile,
              builder: (_, _) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.surahPattern,
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        // `extra` is lost on web refresh / deep links: resolve by id instead.
        final surah =
            state.extra as SurahEntity? ??
            context.surahById(int.parse(state.pathParameters['id']!))!;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<SurahReaderCubit>()),
            BlocProvider(create: (_) => sl<AyatInsightsCubit>()),
          ],
          child: SurahReaderPage(surah: surah),
        );
      },
    ),
    GoRoute(
      path: RouteNames.player,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) => slideUpPage(state, const AudioPlayerPage()),
    ),
    GoRoute(
      path: RouteNames.search,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<SearchBloc>(),
        child: const SearchPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.downloads,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const DownloadsPage(),
    ),
    GoRoute(
      path: RouteNames.memorization,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const MemorizationPage(),
    ),
    GoRoute(
      path: RouteNames.progress,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const PagesProgressPage(),
    ),
    GoRoute(
      path: RouteNames.settings,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SettingsPage(),
    ),
    GoRoute(
      path: RouteNames.privacy,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const PrivacyPolicyPage(),
    ),
    GoRoute(
      path: RouteNames.prayer,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<PrayerCubit>(),
        child: const PrayerPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.ramadan,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<RamadanCubit>(),
        child: RamadanHerePage(locate: sl<DeviceLocation>().current),
      ),
    ),
    GoRoute(
      path: RouteNames.qibla,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<PrayerCubit>(),
        child: const QiblaPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.moon,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<PrayerCubit>(),
        child: const MoonPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.zakat,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<ZakatCubit>(),
        child: const ZakatPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.hadith,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<HadithCubit>(),
        child: const HadithPage(),
      ),
    ),
    GoRoute(
      path: RouteNames.duas,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) =>
          BlocProvider(create: (_) => sl<DuaCubit>(), child: const DuasPage()),
    ),
    GoRoute(
      path: RouteNames.names,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<AsmaCubit>(),
        child: const NamesPage(),
      ),
    ),
  ],
);

Widget _authForm(Widget page) =>
    BlocProvider(create: (_) => sl<AuthFormCubit>(), child: page);

/// Tab switching from inside any page of the shell.
extension AppTabNavigation on BuildContext {
  void goToTab(int index) =>
      StatefulNavigationShell.of(this).goBranch(index, initialLocation: false);
}
