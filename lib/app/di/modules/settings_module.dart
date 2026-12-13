import 'package:get_it/get_it.dart';

import '../../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../../features/settings/domain/repositories/settings_repository.dart';
import '../../../features/settings/domain/usecases/get_settings.dart';
import '../../../features/settings/domain/usecases/save_settings.dart';
import '../../../features/settings/presentation/bloc/settings_cubit.dart';

void registerSettingsModule(GetIt sl) {
  sl
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetSettings(sl()))
    ..registerLazySingleton(() => SaveSettings(sl()))
    ..registerLazySingleton(
      () => SettingsCubit(getSettings: sl(), saveSettings: sl()),
    );
}
