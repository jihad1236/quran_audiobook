import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_it/get_it.dart';

import '../../../features/downloads/data/datasources/downloads_file_datasource.dart';
import '../../../features/downloads/data/datasources/downloads_file_datasource_io.dart';
import '../../../features/downloads/data/datasources/downloads_file_datasource_web.dart';
import '../../../features/downloads/data/repositories/downloads_repository_impl.dart';
import '../../../features/downloads/domain/repositories/downloads_repository.dart';
import '../../../features/downloads/domain/usecases/cancel_surah_download.dart';
import '../../../features/downloads/domain/usecases/delete_download.dart';
import '../../../features/downloads/domain/usecases/download_surah.dart';
import '../../../features/downloads/domain/usecases/get_completed_downloads.dart';
import '../../../features/downloads/domain/usecases/get_local_ayah_path.dart';
import '../../../features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../../../features/quran/domain/usecases/get_surah_ayats.dart';

void registerDownloadsModule(GetIt sl) {
  sl
    // data sources (no file system in the browser)
    ..registerLazySingleton<DownloadsFileDataSource>(
      () => kIsWeb
          ? const UnsupportedDownloadsFileDataSource()
          : IoDownloadsFileDataSource(),
    )
    // repository
    ..registerLazySingleton<DownloadsRepository>(
      () => DownloadsRepositoryImpl(
        files: sl(),
        dio: sl(),
        getAyahAudioUrls: sl(),
        getSurahAyats: sl<GetSurahAyats>(),
      ),
    )
    // use cases
    ..registerLazySingleton(() => GetLocalAyahPath(sl()))
    ..registerLazySingleton(() => GetCompletedDownloads(sl()))
    ..registerLazySingleton(() => DownloadSurah(sl()))
    ..registerLazySingleton(() => CancelSurahDownload(sl()))
    ..registerLazySingleton(() => DeleteDownload(sl()))
    // blocs
    ..registerLazySingleton(
      () => DownloadsBloc(
        getCompletedDownloads: sl(),
        downloadSurah: sl(),
        cancelSurahDownload: sl(),
        deleteDownload: sl(),
      ),
    );
}
