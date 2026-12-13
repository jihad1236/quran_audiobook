import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/zakat_entities.dart';
import '../repositories/zakat_repository.dart';

class CalculateZakat implements UseCase<ZakatResult, ZakatInput> {
  const CalculateZakat(this._repository);

  final ZakatRepository _repository;

  @override
  Future<Either<Failure, ZakatResult>> call(ZakatInput params) =>
      _repository.calculate(params);
}
