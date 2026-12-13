import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/dua_entity.dart';

abstract interface class DuaRepository {
  Future<Either<Failure, List<DuaCategory>>> getCategories();
  Future<Either<Failure, Dua>> getRandom();
  Future<Either<Failure, List<Dua>>> search(String query);
  Future<Either<Failure, List<Dua>>> getCategoryDuas(String categoryId);
}
