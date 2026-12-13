import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/random_ayah.dart';

abstract interface class RandomAyahRepository {
  Future<Either<Failure, RandomAyah>> getRandomAyah();
}
