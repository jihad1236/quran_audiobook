import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/downloads_repository.dart';

class LocalAyahPathParams extends Equatable {
  const LocalAyahPathParams({
    required this.reciterId,
    required this.surahId,
    required this.ayatNumber,
  });

  final String reciterId;
  final int surahId;
  final int ayatNumber;

  @override
  List<Object?> get props => [reciterId, surahId, ayatNumber];
}

/// CONTRACT used by the audio player: path of a downloaded ayah or null.
class GetLocalAyahPath implements UseCase<String?, LocalAyahPathParams> {
  const GetLocalAyahPath(this._repository);

  final DownloadsRepository _repository;

  @override
  Future<Either<Failure, String?>> call(LocalAyahPathParams params) =>
      _repository.localAyahPath(
        params.reciterId,
        params.surahId,
        params.ayatNumber,
      );
}
