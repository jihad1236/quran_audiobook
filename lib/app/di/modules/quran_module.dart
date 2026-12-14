import 'package:get_it/get_it.dart';

import '../../../features/quran/data/datasources/quran_cache_datasource.dart';
import '../../../features/quran/data/repositories/quran_offline_repository_impl.dart';
import '../../../features/quran/domain/repositories/quran_offline_repository.dart';
import '../../../features/quran/domain/usecases/offline_library_usecases.dart';
import '../../../features/quran/presentation/bloc/offline_library_cubit.dart';
import '../../../features/quran/data/datasources/library_prefs_local_datasource.dart';
import '../../../features/quran/data/datasources/quran_local_datasource.dart';
import '../../../features/quran/data/datasources/quran_remote_datasource.dart';
import '../../../features/quran/data/repositories/library_prefs_repository_impl.dart';
import '../../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../../features/quran/domain/repositories/library_prefs_repository.dart';
import '../../../features/quran/domain/repositories/quran_repository.dart';
import '../../../features/quran/domain/usecases/get_ayah_audio_urls.dart';
import '../../../features/quran/domain/usecases/get_reciters.dart';
import '../../../features/quran/domain/usecases/get_similar_verses.dart';
import '../../../features/quran/domain/usecases/get_surah_ayats.dart';
import '../../../features/quran/domain/usecases/get_surahs.dart';
import '../../../features/quran/domain/usecases/get_tafsir.dart';
import '../../../features/quran/domain/usecases/get_words.dart';
import '../../../features/quran/domain/usecases/library_prefs_usecases.dart';
import '../../../features/quran/domain/usecases/search_ayats.dart';
import '../../../features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';

void registerQuranModule(GetIt sl) {
  sl
    // data sources
    ..registerLazySingleton<QuranRemoteDataSource>(
      () => QuranRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<QuranLocalDataSource>(
      () => const QuranLocalDataSourceImpl(),
    )
    ..registerLazySingleton<QuranCacheDataSource>(
      () => QuranCacheDataSourceImpl(sl()),
    )
    ..registerLazySingleton<LibraryPrefsLocalDataSource>(
      () => LibraryPrefsLocalDataSourceImpl(sl()),
    )
    // repositories
    ..registerLazySingleton<LibraryPrefsRepository>(
      () => LibraryPrefsRepositoryImpl(sl()),
    )
    ..registerLazySingleton<QuranRepository>(
      () => QuranRepositoryImpl(
        remote: sl(),
        local: sl(),
        cache: sl(),
        network: sl(),
      ),
    )
    ..registerLazySingleton<QuranOfflineRepository>(
      () =>
          QuranOfflineRepositoryImpl(remote: sl(), cache: sl(), network: sl()),
    )
    // use cases
    ..registerLazySingleton(() => GetSurahs(sl()))
    ..registerLazySingleton(() => GetSurahAyats(sl()))
    ..registerLazySingleton(() => GetReciters(sl()))
    ..registerLazySingleton(() => SearchAyats(sl()))
    ..registerLazySingleton(() => GetAyahAudioUrls(sl()))
    ..registerLazySingleton(() => GetTafsir(sl()))
    ..registerLazySingleton(() => GetWords(sl()))
    ..registerLazySingleton(() => GetSimilarVerses(sl()))
    ..registerLazySingleton(() => LoadLibraryPrefs(sl()))
    ..registerLazySingleton(() => SaveFavoriteSurahs(sl()))
    ..registerLazySingleton(() => SaveRecentSurahs(sl()))
    ..registerLazySingleton(() => SyncQuranLibrary(sl()))
    ..registerLazySingleton(() => GetOfflineLibraryStatus(sl()))
    // blocs
    ..registerLazySingleton(
      () => OfflineLibraryCubit(sync: sl(), getStatus: sl(), network: sl()),
      dispose: (c) => c.close(),
    )
    ..registerFactory(
      () => QuranLibraryBloc(
        getSurahs: sl(),
        loadPrefs: sl(),
        saveFavorites: sl(),
        saveRecents: sl(),
        initialSurahs: sl<QuranLocalDataSource>().surahs(),
      ),
    );
}
