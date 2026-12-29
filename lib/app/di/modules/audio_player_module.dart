import 'package:get_it/get_it.dart';

import '../../../features/audio_player/data/datasources/player_local_datasource.dart';
import '../../../features/audio_player/data/engine/audio_playback_engine_impl.dart';
import '../../../features/audio_player/data/repositories/player_preferences_repository_impl.dart';
import '../../../features/audio_player/domain/engine/audio_playback_engine.dart';
import '../../../features/audio_player/domain/repositories/player_preferences_repository.dart';
import '../../../features/audio_player/domain/usecases/load_initial_playback.dart';
import '../../../features/audio_player/domain/usecases/resolve_playback_source.dart';
import '../../../features/audio_player/domain/usecases/save_player_preferences.dart';
import '../../../features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../features/downloads/domain/usecases/get_local_ayah_path.dart';
import '../../../features/quran/domain/usecases/get_reciters.dart';
import '../../../features/quran/domain/usecases/get_surah_ayats.dart';
import '../../../features/quran/domain/usecases/get_surahs.dart';

void registerAudioPlayerModule(GetIt sl) {
  sl
    // data sources
    ..registerLazySingleton<PlayerLocalDataSource>(
      () => PlayerLocalDataSourceImpl(sl()),
    )
    // engine
    ..registerFactory<AudioPlaybackEngine>(() => AudioPlaybackEngineImpl())
    // repositories
    ..registerLazySingleton<PlayerPreferencesRepository>(
      () => PlayerPreferencesRepositoryImpl(sl()),
    )
    // use cases
    ..registerLazySingleton(
      () => LoadInitialPlayback(
        getReciters: sl<GetReciters>(),
        getSurahs: sl<GetSurahs>(),
        getSurahAyats: sl<GetSurahAyats>(),
        preferences: sl(),
      ),
    )
    // GetLocalAyahPath is owned/registered by the downloads module.
    ..registerLazySingleton(() => ResolvePlaybackSource(sl<GetLocalAyahPath>()))
    ..registerLazySingleton(() => SavePlayerPreferences(sl()))
    // bloc (app-wide)
    ..registerLazySingleton(
      () => AudioPlayerBloc(
        engine: sl(),
        loadInitialPlayback: sl(),
        getSurahs: sl<GetSurahs>(),
        getSurahAyats: sl<GetSurahAyats>(),
        resolveSource: sl(),
        savePreferences: sl(),
      ),
    );
}
