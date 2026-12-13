import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/memorization_entity.dart';
import '../repositories/memorization_repository.dart';

class SaveMemorizationPlans implements UseCase<Unit, List<MemorizationEntity>> {
  const SaveMemorizationPlans(this._repository);

  final MemorizationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(List<MemorizationEntity> params) =>
      _repository.savePlans(params);
}
