import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/word_entity.dart';
import '../repositories/quran_repository.dart';
import 'ayah_ref_params.dart';

class GetWords implements UseCase<List<WordEntity>, AyahRefParams> {
  const GetWords(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<WordEntity>>> call(AyahRefParams params) =>
      _repository.getWords(params.surahId, params.ayah);
}
