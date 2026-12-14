import 'package:get_it/get_it.dart';

import '../../../features/splash/presentation/bloc/splash_cubit.dart';

void registerSplashModule(GetIt sl) {
  sl.registerFactory(() => SplashCubit(isOnboardingCompleted: sl()));
}
