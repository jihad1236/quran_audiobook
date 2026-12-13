import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/zakat_entities.dart';
import '../../domain/repositories/zakat_repository.dart';
import '../datasources/zakat_remote_datasource.dart';

class ZakatRepositoryImpl implements ZakatRepository {
  const ZakatRepositoryImpl(this._remote);

  final ZakatRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, ZakatNisab>> getNisab(String currency) =>
      _guard(() => _remote.fetchNisab(currency));

  @override
  Future<Either<Failure, ZakatResult>> calculate(ZakatInput input) =>
      _guard(() => _remote.calculate(input));

  @override
  Future<Either<Failure, UshrResult>> calculateUshr(UshrInput input) =>
      _guard(() => _remote.calculateUshr(input));
}
