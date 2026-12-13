import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/asma_name_entity.dart';
import '../repositories/asma_repository.dart';

/// Params = weekday (1 = Monday).
class GetDailyAsmaNames implements UseCase<List<AsmaName>, int> {
  const GetDailyAsmaNames(this._repository);
  final AsmaRepository _repository;

  @override
  Future<Either<Failure, List<AsmaName>>> call(int day) =>
      _repository.getDaily(day);
}
