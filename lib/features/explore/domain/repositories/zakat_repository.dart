import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/zakat_entities.dart';

abstract interface class ZakatRepository {
  Future<Either<Failure, ZakatNisab>> getNisab(String currency);

  Future<Either<Failure, ZakatResult>> calculate(ZakatInput input);

  Future<Either<Failure, UshrResult>> calculateUshr(UshrInput input);
}
