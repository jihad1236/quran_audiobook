import 'package:get_it/get_it.dart';

import '../../../features/explore/data/datasources/islamic_content_remote_datasource.dart';
import '../../../features/explore/data/repositories/asma_repository_impl.dart';
import '../../../features/explore/data/repositories/dua_repository_impl.dart';
import '../../../features/explore/data/repositories/hadith_repository_impl.dart';
import '../../../features/explore/domain/repositories/asma_repository.dart';
import '../../../features/explore/domain/repositories/dua_repository.dart';
import '../../../features/explore/domain/repositories/hadith_repository.dart';
import '../../../features/explore/domain/usecases/get_asma_names.dart';
import '../../../features/explore/domain/usecases/get_daily_asma_names.dart';
import '../../../features/explore/domain/usecases/get_dua_categories.dart';
import '../../../features/explore/domain/usecases/get_dua_category_duas.dart';
import '../../../features/explore/domain/usecases/get_hadith_by_number.dart';
import '../../../features/explore/domain/usecases/get_hadith_collection_page.dart';
import '../../../features/explore/domain/usecases/get_hadith_collections.dart';
import '../../../features/explore/domain/usecases/get_random_dua.dart';
import '../../../features/explore/domain/usecases/get_random_hadith.dart';
import '../../../features/explore/domain/usecases/search_asma_names.dart';
import '../../../features/explore/domain/usecases/search_duas.dart';
import '../../../features/explore/domain/usecases/search_hadith.dart';
import '../../../features/explore/presentation/bloc/asma_cubit.dart';
import '../../../features/explore/presentation/bloc/dua_cubit.dart';
import '../../../features/explore/presentation/bloc/hadith_cubit.dart';

/// Hadith / duas / names-of-Allah dependencies.
void registerIslamicContentModule(GetIt sl) {
  sl
    // data source
    ..registerLazySingleton<IslamicContentRemoteDataSource>(
      () => IslamicContentRemoteDataSourceImpl(sl()),
    )
    // repositories
    ..registerLazySingleton<HadithRepository>(() => HadithRepositoryImpl(sl()))
    ..registerLazySingleton<DuaRepository>(() => DuaRepositoryImpl(sl()))
    ..registerLazySingleton<AsmaRepository>(() => AsmaRepositoryImpl(sl()))
    // use cases
    ..registerLazySingleton(() => GetHadithCollections(sl()))
    ..registerLazySingleton(() => GetRandomHadith(sl()))
    ..registerLazySingleton(() => SearchHadith(sl()))
    ..registerLazySingleton(() => GetHadithCollectionPage(sl()))
    ..registerLazySingleton(() => GetHadithByNumber(sl()))
    ..registerLazySingleton(() => GetDuaCategories(sl()))
    ..registerLazySingleton(() => GetRandomDua(sl()))
    ..registerLazySingleton(() => SearchDuas(sl()))
    ..registerLazySingleton(() => GetDuaCategoryDuas(sl()))
    ..registerLazySingleton(() => GetAsmaNames(sl()))
    ..registerLazySingleton(() => SearchAsmaNames(sl()))
    ..registerLazySingleton(() => GetDailyAsmaNames(sl()))
    // cubits (page-scoped)
    ..registerFactory(
      () => HadithCubit(
        getCollections: sl(),
        getRandom: sl(),
        search: sl(),
        getCollectionPage: sl(),
        getByNumber: sl(),
      ),
    )
    ..registerFactory(
      () => DuaCubit(
        getCategories: sl(),
        getRandom: sl(),
        search: sl(),
        getCategoryDuas: sl(),
      ),
    )
    ..registerFactory(
      () => AsmaCubit(getAll: sl(), search: sl(), getDaily: sl()),
    );
}
