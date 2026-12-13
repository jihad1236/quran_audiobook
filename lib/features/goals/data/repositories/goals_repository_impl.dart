import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/goals_snapshot_entity.dart';
import '../../domain/repositories/goals_repository.dart';
import '../datasources/goals_local_datasource.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  const GoalsRepositoryImpl(this._local);

  final GoalsLocalDataSource _local;

  @override
  Either<Failure, GoalsSnapshotEntity> getGoals() {
    try {
      return Right(_local.read());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveGoals(GoalsSnapshotEntity snapshot) async {
    try {
      await _local.write(snapshot);
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
