import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/quran_repository.dart';

class GetAyahAudioUrlsParams extends Equatable {
  const GetAyahAudioUrlsParams(this.surahId, this.reciterId);

  final int surahId;
  final String reciterId;

  @override
  List<Object?> get props => [surahId, reciterId];
}

class GetAyahAudioUrls
    implements UseCase<List<String>, GetAyahAudioUrlsParams> {
  const GetAyahAudioUrls(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<String>>> call(GetAyahAudioUrlsParams params) =>
      _repository.getAyahAudioUrls(params.surahId, params.reciterId);
}
