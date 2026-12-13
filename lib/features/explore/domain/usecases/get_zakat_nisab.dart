import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/zakat_entities.dart';
import '../repositories/zakat_repository.dart';

/// Params: the currency code.
class GetZakatNisab implements UseCase<ZakatNisab, String> {
  const GetZakatNisab(this._repository);

  final ZakatRepository _repository;

  @override
  Future<Either<Failure, ZakatNisab>> call(String params) =>
      _repository.getNisab(params);
}
