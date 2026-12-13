import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dua_entity.dart';
import '../repositories/dua_repository.dart';

class SearchDuas implements UseCase<List<Dua>, String> {
  const SearchDuas(this._repository);
  final DuaRepository _repository;

  @override
  Future<Either<Failure, List<Dua>>> call(String query) =>
      _repository.search(query);
}
