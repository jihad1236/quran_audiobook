import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import '../features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../features/goals/presentation/bloc/goals_cubit.dart';
import '../features/memorization/presentation/bloc/memorization/memorization_bloc.dart';
import '../features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../features/search/presentation/bloc/search/search_bloc.dart';
import '../features/settings/presentation/bloc/settings_cubit.dart';
import 'di/injection_container.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Lets mouse / trackpad / stylus drag-scroll like touch (web & desktop).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // Created once: rebuilding the app (theme change) must not reset navigation.
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<SettingsCubit>()),
        BlocProvider(
          create: (_) => sl<QuranLibraryBloc>()..add(const LoadSurahsEvent()),
        ),
        // Single, app-wide audio controller (never created per screen).
        BlocProvider.value(
          value: sl<AudioPlayerBloc>()..add(const InitAudioPlayerEvent()),
        ),
        BlocProvider.value(value: sl<BookmarksBloc>()),
        BlocProvider.value(value: sl<DownloadsBloc>()),
        BlocProvider.value(value: sl<MemorizationBloc>()),
        BlocProvider.value(value: sl<GoalsCubit>()),
        BlocProvider(create: (_) => sl<SearchBloc>()),
      ],
      child: BlocSelector<SettingsCubit, SettingsState, ThemeMode>(
        selector: (s) => s.themeMode,
        builder: (context, mode) => MaterialApp.router(
          title: 'Tilawa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          scrollBehavior: const AppScrollBehavior(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
