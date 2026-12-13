import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/download_item_entity.dart';
import '../repositories/downloads_repository.dart';

class GetCompletedDownloads
    implements UseCase<List<DownloadItemEntity>, NoParams> {
  const GetCompletedDownloads(this._repository);

  final DownloadsRepository _repository;

  @override
  Future<Either<Failure, List<DownloadItemEntity>>> call(NoParams params) =>
      _repository.getCompletedDownloads();
}
