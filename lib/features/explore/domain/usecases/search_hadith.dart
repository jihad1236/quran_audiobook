import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hadith_entity.dart';
import '../repositories/hadith_repository.dart';

class SearchHadithParams extends Equatable {
  const SearchHadithParams(this.query, {this.collection, this.page = 1});
  final String query;
  final String? collection;
  final int page;

  @override
  List<Object?> get props => [query, collection, page];
}

class SearchHadith implements UseCase<HadithPageData, SearchHadithParams> {
  const SearchHadith(this._repository);
  final HadithRepository _repository;

  @override
  Future<Either<Failure, HadithPageData>> call(SearchHadithParams params) =>
      _repository.search(
        params.query,
        collection: params.collection,
        page: params.page,
      );
}
