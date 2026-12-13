import 'package:get_it/get_it.dart';

import '../../../features/memorization/data/datasources/memorization_local_datasource.dart';
import '../../../features/memorization/data/repositories/memorization_repository_impl.dart';
import '../../../features/memorization/domain/repositories/memorization_repository.dart';
import '../../../features/memorization/domain/usecases/add_memorization_plan.dart';
import '../../../features/memorization/domain/usecases/get_memorization_plans.dart';
import '../../../features/memorization/domain/usecases/save_memorization_plans.dart';
import '../../../features/memorization/domain/usecases/update_memorization_status.dart';
import '../../../features/memorization/presentation/bloc/memorization/memorization_bloc.dart';

void registerMemorizationModule(GetIt sl) {
  sl
    ..registerLazySingleton<MemorizationLocalDataSource>(
      () => MemorizationLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MemorizationRepository>(
      () => MemorizationRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetMemorizationPlans(sl()))
    ..registerLazySingleton(() => const UpdateMemorizationStatus())
    ..registerLazySingleton(() => const AddMemorizationPlan())
    ..registerLazySingleton(() => SaveMemorizationPlans(sl()))
    ..registerLazySingleton(
      () => MemorizationBloc(
        getPlans: sl(),
        updateStatus: sl(),
        addPlan: sl(),
        savePlans: sl(),
      ),
    );
}
