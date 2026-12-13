import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/reciter_entity.dart';
import '../repositories/quran_repository.dart';

class GetReciters implements UseCase<List<ReciterEntity>, NoParams> {
  const GetReciters(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<ReciterEntity>>> call(NoParams params) =>
      _repository.getReciters();
}
