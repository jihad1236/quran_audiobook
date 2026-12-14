import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/core/storage/local_storage.dart';
import 'package:quran_audiobook/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:quran_audiobook/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:quran_audiobook/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:quran_audiobook/features/onboarding/domain/usecases/is_onboarding_completed.dart';
import 'package:quran_audiobook/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:quran_audiobook/features/splash/presentation/bloc/splash_cubit.dart';

class _MemoryStorage implements LocalStorage {
  final Map<String, String> data = {};

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}

void main() {
  late _MemoryStorage storage;
  late OnboardingRepositoryImpl repo;

  setUp(() {
    storage = _MemoryStorage();
    repo = OnboardingRepositoryImpl(OnboardingLocalDataSourceImpl(storage));
  });

  test(
    'first launch: not completed; after complete() it is remembered',
    () async {
      final isDone = IsOnboardingCompleted(repo);
      expect(isDone(), isFalse);

      final cubit = OnboardingCubit(
        completeOnboarding: CompleteOnboarding(repo),
      );
      await cubit.complete();
      expect(cubit.state, isTrue);

      // A brand new repository over the same storage (= next app launch).
      final nextLaunch = IsOnboardingCompleted(
        OnboardingRepositoryImpl(OnboardingLocalDataSourceImpl(storage)),
      );
      expect(nextLaunch(), isTrue);
      await cubit.close();
    },
  );

  test(
    'splash routes to onboarding on first launch, home afterwards',
    () async {
      final first = SplashCubit(
        isOnboardingCompleted: IsOnboardingCompleted(repo),
        delay: Duration.zero,
      )..start();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(first.state.status, SplashStatus.ready);
      expect(first.state.nextRoute, RouteNames.onboarding);
      await first.close();

      await repo.markCompleted();
      final later = SplashCubit(
        isOnboardingCompleted: IsOnboardingCompleted(repo),
        delay: Duration.zero,
      )..start();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(later.state.nextRoute, RouteNames.home);
      await later.close();
    },
  );
}
