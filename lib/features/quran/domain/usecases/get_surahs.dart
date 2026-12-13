import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/surah_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahs implements UseCase<List<SurahEntity>, NoParams> {
  const GetSurahs(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<SurahEntity>>> call(NoParams params) =>
      _repository.getSurahs();
}
