import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/goals_snapshot_entity.dart';
import '../repositories/goals_repository.dart';

/// Synchronous load (local storage read) used at cubit creation.
class GetGoals {
  const GetGoals(this._repository);

  final GoalsRepository _repository;

  Either<Failure, GoalsSnapshotEntity> call() => _repository.getGoals();
}
