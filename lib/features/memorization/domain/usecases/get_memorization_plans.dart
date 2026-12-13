import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorization_entity.dart';
import '../repositories/memorization_repository.dart';

/// Synchronous load (local storage read) used at bloc creation.
class GetMemorizationPlans {
  const GetMemorizationPlans(this._repository);

  final MemorizationRepository _repository;

  Either<Failure, List<MemorizationEntity>> call() => _repository.getPlans();
}
