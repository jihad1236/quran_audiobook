import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hadith_entity.dart';
import '../repositories/hadith_repository.dart';

class HadithNumberParams extends Equatable {
  const HadithNumberParams(this.collection, this.number);
  final String collection;

  /// May be a decimal such as `402.2`.
  final String number;

  @override
  List<Object?> get props => [collection, number];
}

class GetHadithByNumber implements UseCase<Hadith, HadithNumberParams> {
  const GetHadithByNumber(this._repository);
  final HadithRepository _repository;

  @override
  Future<Either<Failure, Hadith>> call(HadithNumberParams params) =>
      _repository.getByNumber(params.collection, params.number);
}
