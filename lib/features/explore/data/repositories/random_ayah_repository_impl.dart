import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/random_ayah.dart';
import '../../domain/repositories/random_ayah_repository.dart';
import '../datasources/random_ayah_remote_datasource.dart';

class RandomAyahRepositoryImpl implements RandomAyahRepository {
  const RandomAyahRepositoryImpl(this._remote);

  final RandomAyahRemoteDataSource _remote;

  @override
  Future<Either<Failure, RandomAyah>> getRandomAyah() async {
    try {
      return Right(await _remote.fetchRandomAyah());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
