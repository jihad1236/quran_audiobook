import '../entities/sync_progress.dart';

/// Downloads the whole Quran text to the device so the app works offline.
abstract interface class QuranOfflineRepository {
  /// Fetches every surah not yet stored (cancel by cancelling the
  /// subscription). Completes when finished, offline, or out of retries;
  /// check [status] afterwards.
  Stream<SyncProgress> syncLibrary();

  Future<OfflineLibraryStatus> status();
}
