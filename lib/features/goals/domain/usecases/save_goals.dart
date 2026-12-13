import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goals_snapshot_entity.dart';
import '../repositories/goals_repository.dart';

class SaveGoals implements UseCase<Unit, GoalsSnapshotEntity> {
  const SaveGoals(this._repository);

  final GoalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(GoalsSnapshotEntity params) =>
      _repository.saveGoals(params);
}
