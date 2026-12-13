import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/downloads_repository.dart';
import 'surah_download_params.dart';

class CancelSurahDownload implements UseCase<Unit, SurahDownloadParams> {
  const CancelSurahDownload(this._repository);

  final DownloadsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SurahDownloadParams params) =>
      _repository.cancelDownload(params.reciterId, params.surahId);
}
