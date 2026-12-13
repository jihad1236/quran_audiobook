import 'package:get_it/get_it.dart';

import '../../../features/home/domain/usecases/get_daily_ayah.dart';
import '../../../features/home/presentation/bloc/home_cubit.dart';

/// Home feature dependencies (data sources, repository, use cases, blocs).
void registerHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton(() => GetDailyAyah(sl()))
    ..registerFactory(() => HomeCubit(sl())..load());
}
