import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/goals_snapshot_entity.dart';

abstract interface class GoalsRepository {
  /// Synchronous read so the UI has data on the first frame.
  Either<Failure, GoalsSnapshotEntity> getGoals();

  Future<Either<Failure, Unit>> saveGoals(GoalsSnapshotEntity snapshot);
}
