import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dua_entity.dart';
import '../repositories/dua_repository.dart';

class GetDuaCategoryDuas implements UseCase<List<Dua>, String> {
  const GetDuaCategoryDuas(this._repository);
  final DuaRepository _repository;

  @override
  Future<Either<Failure, List<Dua>>> call(String categoryId) =>
      _repository.getCategoryDuas(categoryId);
}
