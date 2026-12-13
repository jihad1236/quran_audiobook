import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith_entity.dart';

abstract interface class HadithRepository {
  Future<Either<Failure, List<HadithCollection>>> getCollections();
  Future<Either<Failure, Hadith>> getRandom();
  Future<Either<Failure, List<Hadith>>> search(
    String query, {
    String? collection,
  });
  Future<Either<Failure, List<Hadith>>> getCollectionPage(
    String collection,
    int page,
  );
}
