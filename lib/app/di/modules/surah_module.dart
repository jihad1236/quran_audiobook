import 'package:get_it/get_it.dart';

import '../../../features/surah/presentation/bloc/ayat_insights_cubit.dart';
import '../../../features/surah/presentation/bloc/surah_reader_cubit.dart';

/// Surah reader dependencies. Data/use cases live in the quran feature.
void registerSurahModule(GetIt sl) {
  sl
    ..registerFactory(() => SurahReaderCubit(getSurahAyats: sl()))
    ..registerFactory(
      () => AyatInsightsCubit(
        getTafsir: sl(),
        getWords: sl(),
        getSimilarVerses: sl(),
      ),
    );
}
