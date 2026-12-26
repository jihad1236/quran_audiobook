import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';

import '../../../core/sync/cloud_sync_service.dart';
import '../../../features/auth/data/repositories/disabled_auth_repository.dart';
import '../../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../../features/auth/presentation/bloc/auth_form_cubit.dart';

void registerAuthModule(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => Firebase.apps.isEmpty
          ? const DisabledAuthRepository()
          : FirebaseAuthRepository(
              FirebaseAuth.instance,
              FirebaseFirestore.instance,
            ),
    )
    ..registerLazySingleton(
      () => AuthCubit(
        sl(),
        beforeSignOut: () => sl<CloudSyncService>().flush(),
        beforeDelete: () => sl<CloudSyncService>().pause(),
        afterDelete: (deleted) =>
            sl<CloudSyncService>().resume(restore: !deleted),
      ),
    )
    ..registerFactory(() => AuthFormCubit(sl()));
}
