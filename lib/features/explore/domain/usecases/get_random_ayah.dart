import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/random_ayah.dart';
import '../repositories/random_ayah_repository.dart';

class GetRandomAyah implements UseCase<RandomAyah, NoParams> {
  const GetRandomAyah(this._repository);

  final RandomAyahRepository _repository;

  @override
  Future<Either<Failure, RandomAyah>> call(NoParams params) =>
      _repository.getRandomAyah();
}
