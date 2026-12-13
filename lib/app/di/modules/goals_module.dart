import 'package:get_it/get_it.dart';

import '../../../features/goals/data/datasources/goals_local_datasource.dart';
import '../../../features/goals/data/repositories/goals_repository_impl.dart';
import '../../../features/goals/domain/repositories/goals_repository.dart';
import '../../../features/goals/domain/usecases/get_goals.dart';
import '../../../features/goals/domain/usecases/increment_goal.dart';
import '../../../features/goals/domain/usecases/save_goals.dart';
import '../../../features/goals/domain/usecases/update_reading_position.dart';
import '../../../features/goals/presentation/bloc/goals_cubit.dart';

void registerGoalsModule(GetIt sl) {
  sl
    ..registerLazySingleton<GoalsLocalDataSource>(
      () => GoalsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<GoalsRepository>(() => GoalsRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetGoals(sl()))
    ..registerLazySingleton(() => const IncrementGoal())
    ..registerLazySingleton(() => const UpdateReadingPosition())
    ..registerLazySingleton(() => SaveGoals(sl()))
    ..registerLazySingleton(
      () => GoalsCubit(
        getGoals: sl(),
        incrementGoal: sl(),
        updateReadingPosition: sl(),
        saveGoals: sl(),
      ),
    );
}
