import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hadith_entity.dart';
import '../repositories/hadith_repository.dart';

class GetRandomHadith implements UseCase<Hadith, NoParams> {
  const GetRandomHadith(this._repository);
  final HadithRepository _repository;

  @override
  Future<Either<Failure, Hadith>> call(NoParams params) =>
      _repository.getRandom();
}
