import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/download_progress_entity.dart';
import '../repositories/downloads_repository.dart';
import 'surah_download_params.dart';

/// Streams the progress of downloading every ayah of a surah.
class DownloadSurah
    implements
        StreamUseCase<
          Either<Failure, DownloadProgressEntity>,
          SurahDownloadParams
        > {
  const DownloadSurah(this._repository);

  final DownloadsRepository _repository;

  @override
  Stream<Either<Failure, DownloadProgressEntity>> call(
    SurahDownloadParams params,
  ) => _repository.downloadSurah(params.reciterId, params.surahId);
}
