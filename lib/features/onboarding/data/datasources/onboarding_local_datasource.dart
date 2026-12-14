import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';

abstract interface class OnboardingLocalDataSource {
  bool isCompleted();

  Future<void> markCompleted();
}

class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  const OnboardingLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  bool isCompleted() => _storage.getString(StorageKeys.onboardingDone) == '1';

  @override
  Future<void> markCompleted() =>
      _storage.setString(StorageKeys.onboardingDone, '1');
}
