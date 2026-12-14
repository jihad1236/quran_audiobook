import '../entities/sync_progress.dart';
import '../repositories/quran_offline_repository.dart';

class SyncQuranLibrary {
  const SyncQuranLibrary(this._repository);

  final QuranOfflineRepository _repository;

  Stream<SyncProgress> call() => _repository.syncLibrary();
}

class GetOfflineLibraryStatus {
  const GetOfflineLibraryStatus(this._repository);

  final QuranOfflineRepository _repository;

  Future<OfflineLibraryStatus> call() => _repository.status();
}
