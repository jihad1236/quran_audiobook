import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/asma_name_entity.dart';
import '../../domain/repositories/asma_repository.dart';
import '../datasources/islamic_content_remote_datasource.dart';

class AsmaRepositoryImpl implements AsmaRepository {
  const AsmaRepositoryImpl(this._remote);
  final IslamicContentRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<AsmaName>>> getAll() =>
      _guard(_remote.fetchAsmaNames);

  @override
  Future<Either<Failure, List<AsmaName>>> search(String query) =>
      _guard(() => _remote.searchAsmaNames(query));

  @override
  Future<Either<Failure, List<AsmaName>>> getDaily(int day) =>
      _guard(() => _remote.fetchDailyAsmaNames(day));
}
