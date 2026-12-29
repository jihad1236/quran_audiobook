import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/hadith_entity.dart';
import '../../domain/repositories/hadith_repository.dart';
import '../datasources/islamic_content_remote_datasource.dart';

class HadithRepositoryImpl implements HadithRepository {
  const HadithRepositoryImpl(this._remote);
  final IslamicContentRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<HadithCollection>>> getCollections() =>
      _guard(_remote.fetchHadithCollections);

  @override
  Future<Either<Failure, Hadith>> getRandom() =>
      _guard(_remote.fetchRandomHadith);

  @override
  Future<Either<Failure, HadithPageData>> search(
    String query, {
    String? collection,
    int page = 1,
  }) => _guard(
    () => _remote.searchHadith(query, collection: collection, page: page),
  );

  @override
  Future<Either<Failure, HadithPageData>> getCollectionPage(
    String collection,
    int page,
  ) => _guard(() => _remote.fetchHadithCollectionPage(collection, page));

  @override
  Future<Either<Failure, Hadith>> getByNumber(
    String collection,
    String number,
  ) => _guard(() => _remote.fetchHadithByNumber(collection, number));
}
