import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/similar_verse_entity.dart';
import '../repositories/quran_repository.dart';
import 'ayah_ref_params.dart';

class GetSimilarVerses
    implements UseCase<List<SimilarVerseEntity>, AyahRefParams> {
  const GetSimilarVerses(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<SimilarVerseEntity>>> call(
    AyahRefParams params,
  ) => _repository.getSimilarVerses(params.surahId, params.ayah);
}
