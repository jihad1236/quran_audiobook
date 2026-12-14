import 'package:get_it/get_it.dart';

import '../../../features/onboarding/data/datasources/onboarding_local_datasource.dart';
import '../../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../../features/onboarding/domain/usecases/complete_onboarding.dart';
import '../../../features/onboarding/domain/usecases/is_onboarding_completed.dart';
import '../../../features/onboarding/presentation/bloc/onboarding_cubit.dart';

void registerOnboardingModule(GetIt sl) {
  sl
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => IsOnboardingCompleted(sl()))
    ..registerLazySingleton(() => CompleteOnboarding(sl()))
    ..registerFactory(() => OnboardingCubit(completeOnboarding: sl()));
}
