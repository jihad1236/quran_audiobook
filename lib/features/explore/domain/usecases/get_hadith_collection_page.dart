import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hadith_entity.dart';
import '../repositories/hadith_repository.dart';

class HadithCollectionPageParams extends Equatable {
  const HadithCollectionPageParams(this.collection, this.page);
  final String collection;
  final int page;

  @override
  List<Object?> get props => [collection, page];
}

class GetHadithCollectionPage
    implements UseCase<HadithPageData, HadithCollectionPageParams> {
  const GetHadithCollectionPage(this._repository);
  final HadithRepository _repository;

  @override
  Future<Either<Failure, HadithPageData>> call(
    HadithCollectionPageParams params,
  ) => _repository.getCollectionPage(params.collection, params.page);
}
