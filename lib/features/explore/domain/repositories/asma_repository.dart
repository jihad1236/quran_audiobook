import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/asma_name_entity.dart';

abstract interface class AsmaRepository {
  Future<Either<Failure, List<AsmaName>>> getAll();
  Future<Either<Failure, List<AsmaName>>> search(String query);

  /// [day] follows [DateTime.weekday] (1 = Monday).
  Future<Either<Failure, List<AsmaName>>> getDaily(int day);
}
