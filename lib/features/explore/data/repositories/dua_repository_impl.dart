import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import '../datasources/islamic_content_remote_datasource.dart';

class DuaRepositoryImpl implements DuaRepository {
  const DuaRepositoryImpl(this._remote);
  final IslamicContentRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<DuaCategory>>> getCategories() =>
      _guard(_remote.fetchDuaCategories);

  @override
  Future<Either<Failure, Dua>> getRandom() => _guard(_remote.fetchRandomDua);

  @override
  Future<Either<Failure, List<Dua>>> search(String query) =>
      _guard(() => _remote.searchDuas(query));

  @override
  Future<Either<Failure, List<Dua>>> getCategoryDuas(String categoryId) =>
      _guard(() => _remote.fetchCategoryDuas(categoryId));
}
