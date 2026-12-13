import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/download_item_entity.dart';
import '../entities/download_progress_entity.dart';

/// Shown instead of the download controls where files can't be stored.
const downloadsUnsupportedMessage =
    "Offline downloads aren't available in the browser";

/// Offline audio storage. The downloads feature owns this contract; the audio
/// player depends only on [localAyahPath].
///
/// CONTRACT (do not change the signature of `localAyahPath`): returns the
/// absolute path of a downloaded ayah, or `Right(null)` when it is not on
/// disk (always `Right(null)` on web).
abstract interface class DownloadsRepository {
  Future<Either<Failure, String?>> localAyahPath(
    String reciterId,
    int surahId,
    int ayatNumber,
  );

  /// Every fully downloaded surah on disk (empty on web).
  Future<Either<Failure, List<DownloadItemEntity>>> getCompletedDownloads();

  /// Downloads the missing ayah files of a surah one by one, emitting progress
  /// (last event has `isDone`). Already saved files are skipped so a retry
  /// resumes where it stopped. Cancel with [cancelDownload].
  Stream<Either<Failure, DownloadProgressEntity>> downloadSurah(
    String reciterId,
    int surahId,
  );

  /// Aborts a running [downloadSurah] (keeps the files already saved).
  Future<Either<Failure, Unit>> cancelDownload(String reciterId, int surahId);

  Future<Either<Failure, Unit>> deleteDownload(String reciterId, int surahId);
}
