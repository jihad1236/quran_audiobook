import 'package:get_it/get_it.dart';

import '../../reminders/azan_service.dart';
import '../../../core/location/device_location.dart';
import '../../../features/explore/data/datasources/prayer_remote_datasource.dart';
import '../../../features/explore/data/datasources/random_ayah_remote_datasource.dart';
import '../../../features/explore/data/datasources/zakat_remote_datasource.dart';
import '../../../features/explore/data/repositories/prayer_repository_impl.dart';
import '../../../features/explore/data/repositories/random_ayah_repository_impl.dart';
import '../../../features/explore/data/repositories/zakat_repository_impl.dart';
import '../../../features/explore/domain/repositories/prayer_repository.dart';
import '../../../features/explore/domain/repositories/random_ayah_repository.dart';
import '../../../features/explore/domain/repositories/zakat_repository.dart';
import '../../../features/explore/domain/usecases/calculate_ushr.dart';
import '../../../features/explore/domain/usecases/calculate_zakat.dart';
import '../../../features/explore/domain/usecases/get_prayer_dashboard.dart';
import '../../../features/explore/domain/usecases/get_ramadan_timetable.dart';
import '../../../features/explore/domain/usecases/get_random_ayah.dart';
import '../../../features/explore/domain/usecases/get_zakat_nisab.dart';
import '../../../features/explore/presentation/bloc/hub/random_ayah_cubit.dart';
import '../../../features/explore/presentation/bloc/prayer/prayer_cubit.dart';
import '../../../features/explore/presentation/bloc/ramadan/ramadan_cubit.dart';
import '../../../features/explore/presentation/bloc/zakat/zakat_cubit.dart';

/// Explore hub, prayer/Qibla/Ramadan and zakat dependencies.
void registerExploreModule(GetIt sl) {
  sl
    ..registerLazySingleton(() => DeviceLocation(sl()))
    ..registerLazySingleton(
      () => AzanService(
        sl(),
        sl(),
        locate: () => sl<DeviceLocation>().current(prompt: false),
      ),
    )
    // data sources
    ..registerLazySingleton<PrayerRemoteDataSource>(
      () => PrayerRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ZakatRemoteDataSource>(
      () => ZakatRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<RandomAyahRemoteDataSource>(
      () => RandomAyahRemoteDataSourceImpl(sl()),
    )
    // repositories
    ..registerLazySingleton<PrayerRepository>(() => PrayerRepositoryImpl(sl()))
    ..registerLazySingleton<ZakatRepository>(() => ZakatRepositoryImpl(sl()))
    ..registerLazySingleton<RandomAyahRepository>(
      () => RandomAyahRepositoryImpl(sl()),
    )
    // use cases
    ..registerLazySingleton(() => GetPrayerDashboard(sl()))
    ..registerLazySingleton(() => GetRamadanTimetable(sl()))
    ..registerLazySingleton(() => GetZakatNisab(sl()))
    ..registerLazySingleton(() => CalculateZakat(sl()))
    ..registerLazySingleton(() => CalculateUshr(sl()))
    ..registerLazySingleton(() => GetRandomAyah(sl()))
    // blocs (screen-scoped)
    ..registerFactory(
      () => PrayerCubit(sl(), locate: sl<DeviceLocation>().current),
    )
    ..registerFactory(() => RamadanCubit(sl()))
    ..registerFactory(() => RandomAyahCubit(sl()))
    ..registerFactory(() => ZakatCubit(sl(), sl(), sl()));
}
