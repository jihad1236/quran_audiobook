import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/dio_client.dart';
import 'core/theme/quran_theme.dart';
import 'data/repositories/quran_repository.dart';
import 'features/audio_player/bloc/audio_player_bloc.dart';
import 'features/bookmarks/bloc/bookmarks_bloc.dart';
import 'features/downloads/bloc/downloads_bloc.dart';
import 'features/goals/bloc/goals_cubit.dart';
import 'features/memorization/bloc/memorization_bloc.dart';
import 'features/navigation/bloc/navigation_cubit.dart';
import 'features/quran/bloc/quran_library_bloc.dart';
import 'features/search/bloc/search_bloc.dart';
import 'features/settings/bloc/settings_cubit.dart';
import 'features/splash/screens/splash_screen.dart';

void main() {
  runApp(const QuranAudiobookApp());
}

//new app
class QuranAudiobookApp extends StatelessWidget {
  const QuranAudiobookApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Live UmmahAPI; the repository falls back to bundled data when offline.
    final dioClient = DioClient();
    final repository = QuranRepository(dioClient: dioClient);

    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit()),
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(
            create: (_) =>
                QuranLibraryBloc(repository: repository)
                  ..add(const LoadSurahsEvent()),
          ),
          // Single, app-wide audio controller (never created per screen).
          BlocProvider(
            create: (_) =>
                AudioPlayerBloc(repository: repository)
                  ..add(const InitAudioPlayerEvent()),
          ),
          BlocProvider(create: (_) => BookmarksBloc()),
          BlocProvider(
            create: (_) =>
                DownloadsBloc(repository: repository, dioClient: dioClient),
          ),
          BlocProvider(create: (_) => MemorizationBloc()),
          BlocProvider(create: (_) => GoalsCubit()),
          BlocProvider(create: (_) => SearchBloc(repository: repository)),
        ],
        child: BlocSelector<SettingsCubit, SettingsState, ThemeMode>(
          selector: (s) => s.themeMode,
          builder: (context, mode) => MaterialApp(
            title: 'Al-Quran AudioBook',
            debugShowCheckedModeBanner: false,
            theme: QuranAppTheme.light(),
            darkTheme: QuranAppTheme.dark(),
            themeMode: mode,
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
