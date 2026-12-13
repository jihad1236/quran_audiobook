import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/tafsir_entity.dart';
import '../repositories/quran_repository.dart';

class GetTafsirParams extends Equatable {
  const GetTafsirParams(this.sourceKey, this.surahId, this.ayah);

  final String sourceKey;
  final int surahId;
  final int ayah;

  @override
  List<Object?> get props => [sourceKey, surahId, ayah];
}

class GetTafsir implements UseCase<TafsirEntity, GetTafsirParams> {
  const GetTafsir(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, TafsirEntity>> call(GetTafsirParams params) =>
      _repository.getTafsir(params.sourceKey, params.surahId, params.ayah);
}
