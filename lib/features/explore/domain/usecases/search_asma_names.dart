import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/asma_name_entity.dart';
import '../repositories/asma_repository.dart';

class SearchAsmaNames implements UseCase<List<AsmaName>, String> {
  const SearchAsmaNames(this._repository);
  final AsmaRepository _repository;

  @override
  Future<Either<Failure, List<AsmaName>>> call(String query) =>
      _repository.search(query);
}
