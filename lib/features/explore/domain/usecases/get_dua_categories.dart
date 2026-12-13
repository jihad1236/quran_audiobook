import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dua_entity.dart';
import '../repositories/dua_repository.dart';

class GetDuaCategories implements UseCase<List<DuaCategory>, NoParams> {
  const GetDuaCategories(this._repository);
  final DuaRepository _repository;

  @override
  Future<Either<Failure, List<DuaCategory>>> call(NoParams params) =>
      _repository.getCategories();
}
