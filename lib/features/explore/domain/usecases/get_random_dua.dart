import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dua_entity.dart';
import '../repositories/dua_repository.dart';

class GetRandomDua implements UseCase<Dua, NoParams> {
  const GetRandomDua(this._repository);
  final DuaRepository _repository;

  @override
  Future<Either<Failure, Dua>> call(NoParams params) => _repository.getRandom();
}
