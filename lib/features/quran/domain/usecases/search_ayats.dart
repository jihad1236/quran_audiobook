import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/ayat_entity.dart';
import '../repositories/quran_repository.dart';

class SearchAyats implements UseCase<List<AyatEntity>, String> {
  const SearchAyats(this._repository);

  final QuranRepository _repository;

  @override
  Future<Either<Failure, List<AyatEntity>>> call(String query) =>
      _repository.searchAyats(query);
}
