import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/zakat_entities.dart';
import '../repositories/zakat_repository.dart';

class CalculateUshr implements UseCase<UshrResult, UshrInput> {
  const CalculateUshr(this._repository);

  final ZakatRepository _repository;

  @override
  Future<Either<Failure, UshrResult>> call(UshrInput params) =>
      _repository.calculateUshr(params);
}
