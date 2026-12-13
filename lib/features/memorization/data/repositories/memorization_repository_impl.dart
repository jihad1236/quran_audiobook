import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/memorization_entity.dart';
import '../../domain/repositories/memorization_repository.dart';
import '../datasources/memorization_local_datasource.dart';

class MemorizationRepositoryImpl implements MemorizationRepository {
  const MemorizationRepositoryImpl(this._local);

  final MemorizationLocalDataSource _local;

  @override
  Either<Failure, List<MemorizationEntity>> getPlans() {
    try {
      return Right(_local.read());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> savePlans(
    List<MemorizationEntity> items,
  ) async {
    try {
      await _local.write(items);
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
