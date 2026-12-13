import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/ayat_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahAyatsParams extends Equatable {
  const GetSurahAyatsParams(this.surahId, {this.reciterId = '1'});

  final int surahId;
  final String reciterId;

  @override
  List<Object?> get props => [surahId, reciterId];
}

class GetSurahAyats implements UseCase<List<AyatEntity>, GetSurahAyatsParams> {
  const GetSurahAyats(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<AyatEntity>>> call(GetSurahAyatsParams params) =>
      _repository.getSurahAyats(params.surahId, reciterId: params.reciterId);
}
