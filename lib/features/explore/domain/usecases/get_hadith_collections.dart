import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hadith_entity.dart';
import '../repositories/hadith_repository.dart';

class GetHadithCollections
    implements UseCase<List<HadithCollection>, NoParams> {
  const GetHadithCollections(this._repository);
  final HadithRepository _repository;

  @override
  Future<Either<Failure, List<HadithCollection>>> call(NoParams params) =>
      _repository.getCollections();
}
