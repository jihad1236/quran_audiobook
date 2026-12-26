import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../features/auth/domain/entities/app_user.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/bloc/auth_cubit.dart';
import '../features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import '../features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../features/goals/presentation/bloc/goals_cubit.dart';
import '../features/memorization/presentation/bloc/memorization/memorization_bloc.dart';
import '../features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../features/search/presentation/bloc/search/search_bloc.dart';
import '../features/settings/presentation/bloc/settings_cubit.dart';
import '../features/onboarding/domain/usecases/is_onboarding_completed.dart';
import '../core/network/network_info.dart';
import '../core/sync/cloud_sync_service.dart';
import '../features/quran/presentation/bloc/offline_library_cubit.dart';
import 'connectivity/connectivity_cubit.dart';
import 'connectivity/connectivity_listener.dart';
import 'di/injection_container.dart';
import 'reminders/azan_service.dart';
import 'reminders/reminder_service.dart';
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
  late final GoRouter _router = createAppRouter(
    isOnboardingCompleted: sl<IsOnboardingCompleted>().call,
    auth: sl<AuthRepository>(),
  );

  late final ConnectivityCubit _connectivity = ConnectivityCubit(
    sl<NetworkInfo>(),
  );

  StreamSubscription<void>? _dataReplaced;
  late final AppLifecycleListener _lifecycle;

  /// Signing in or out swaps the stored data: blocs must read it again.
  void _reloadUserData() {
    sl<GoalsCubit>().reload();
    sl<BookmarksBloc>().add(const ReloadBookmarksEvent());
    sl<MemorizationBloc>().add(const ReloadMemorizationEvent());
    sl<SettingsCubit>().reload();
    _library.add(const ReloadLibraryPrefsEvent());
  }

  late final QuranLibraryBloc _library = sl<QuranLibraryBloc>()
    ..add(const LoadSurahsEvent());

  @override
  void initState() {
    super.initState();
    final sync = sl<CloudSyncService>();
    _dataReplaced = sync.dataReplaced.listen((_) => _reloadUserData());
    sync.start(sl<AuthRepository>().userChanges().map((u) => u?.id));
    _lifecycle = AppLifecycleListener(
      onPause: sync.flush,
      onResume: sync.retry,
    );
    // After the first frame: keep startup free of IO.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connectivity.start();
      sl<OfflineLibraryCubit>().start();
      // Tops up the azan alarms with the coming weeks.
      if (AzanService.isSupported) sl<AzanService>().sync();
      // Gentle daily reminder (max 3 times ever), after the UI has settled.
      _reminderTimer = Timer(const Duration(seconds: 4), () {
        if (mounted && sl<SettingsCubit>().state.dailyReminderEnabled) {
          sl<ReminderService>().maybeShow();
        }
      });
    });
  }

  Timer? _reminderTimer;
  Timer? _listeningFlushTimer;
  DateTime? _listeningSegmentStart;

  void _startListeningTracker() {
    _listeningSegmentStart ??= DateTime.now();
    _listeningFlushTimer ??= Timer.periodic(
      const Duration(seconds: 15),
      (_) => _flushListeningSegment(keepRunning: true),
    );
  }

  void _flushListeningSegment({required bool keepRunning}) {
    final start = _listeningSegmentStart;
    if (start != null) {
      final now = DateTime.now();
      final elapsed = now.difference(start).inSeconds;
      _listeningSegmentStart = keepRunning ? now : null;
      if (elapsed > 0) {
        sl<GoalsCubit>().recordListeningSeconds(elapsed);
      }
    }
    if (!keepRunning) {
      _listeningFlushTimer?.cancel();
      _listeningFlushTimer = null;
    }
  }

  @override
  void dispose() {
    _flushListeningSegment(keepRunning: false);
    _reminderTimer?.cancel();
    _connectivity.close();
    _router.dispose();
    _dataReplaced?.cancel();
    _lifecycle.dispose();
    _library.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider.value(value: sl<ReminderService>()),
        BlocProvider.value(value: _connectivity),
        BlocProvider.value(value: sl<AuthCubit>()),
        BlocProvider.value(value: sl<OfflineLibraryCubit>()),
        BlocProvider.value(value: sl<SettingsCubit>()),
        BlocProvider.value(value: _library),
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
      child: MultiBlocListener(
        listeners: [
          // Stop recitation when the user logs out.
          BlocListener<AuthCubit, AppUser?>(
            listenWhen: (p, c) => p != null && c == null,
            listener: (context, _) {
              final player = context.read<AudioPlayerBloc>();
              if (player.state.isPlaying) {
                player.add(const TogglePlayPauseEvent());
              }
            },
          ),
          // Whenever the user listens to any Surah/Ayat, automatically download
          // the full Surah in the background into local storage and show it in
          // the Downloads tab.
          BlocListener<AudioPlayerBloc, AudioPlayerState>(
            listenWhen: (p, c) =>
                !kIsWeb &&
                c.isPlaying &&
                c.currentSurah != null &&
                c.selectedReciter != null &&
                (!p.isPlaying ||
                    p.currentSurah?.id != c.currentSurah?.id ||
                    p.selectedReciter?.id != c.selectedReciter?.id),
            listener: (context, state) async {
              final wifiOnly = context
                  .read<SettingsCubit>()
                  .state
                  .downloadOverWifiOnly;
              final kind = await sl<NetworkInfo>().kind;
              if (kind == ConnectionKind.none) return;
              if (wifiOnly && kind == ConnectionKind.mobile) return;
              if (!context.mounted) return;
              final surah = state.currentSurah!;
              final reciter = state.selectedReciter!;
              final downloads = context.read<DownloadsBloc>();
              if (downloads.state.find(surah.id, reciter.id) == null) {
                downloads.add(StartDownloadEvent(surah, reciter));
              }
            },
          ),
          // Track real listening time and persist daily/weekly stats & streaks.
          BlocListener<AudioPlayerBloc, AudioPlayerState>(
            listenWhen: (p, c) => p.isPlaying != c.isPlaying,
            listener: (context, state) {
              if (state.isPlaying) {
                _startListeningTracker();
              } else {
                _flushListeningSegment(keepRunning: false);
              }
            },
          ),
          // Keep persisted reading/listening position in sync as ayats advance.
          BlocListener<AudioPlayerBloc, AudioPlayerState>(
            listenWhen: (p, c) =>
                c.isPlaying &&
                c.currentSurah != null &&
                c.currentAyat != null &&
                (!p.isPlaying ||
                    p.currentSurah?.id != c.currentSurah?.id ||
                    p.currentAyat?.ayatNumber != c.currentAyat?.ayatNumber),
            listener: (context, state) {
              final surah = state.currentSurah!;
              final ayat = state.currentAyat!;
              final goals = context.read<GoalsCubit>();
              final rp = goals.state.readingProgress;
              if (rp.surahId == surah.id && rp.ayatNumber == ayat.ayatNumber) {
                return;
              }
              goals.updateReadingPosition(
                surahId: surah.id,
                surahName: surah.nameEnglish,
                ayatNumber: ayat.ayatNumber,
                totalAyatInSurah: surah.totalAyat,
                reciterName: state.selectedReciter?.name,
                lastAudioPositionSeconds: state.positionSeconds,
              );
            },
          ),
        ],
        child: BlocSelector<SettingsCubit, SettingsState, ThemeMode>(
          selector: (s) => s.themeMode,
          builder: (context, mode) => MaterialApp.router(
            title: 'Tilawa',
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                ConnectivityListener(child: child ?? const SizedBox.shrink()),
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            scrollBehavior: const AppScrollBehavior(),
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
