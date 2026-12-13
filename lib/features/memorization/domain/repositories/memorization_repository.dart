import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorization_entity.dart';

abstract interface class MemorizationRepository {
  /// Synchronous read so the UI has data on the first frame.
  Either<Failure, List<MemorizationEntity>> getPlans();

  Future<Either<Failure, Unit>> savePlans(List<MemorizationEntity> items);
}
