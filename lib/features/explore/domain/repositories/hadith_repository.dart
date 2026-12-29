import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith_entity.dart';

abstract interface class HadithRepository {
  Future<Either<Failure, List<HadithCollection>>> getCollections();
  Future<Either<Failure, Hadith>> getRandom();
  Future<Either<Failure, HadithPageData>> search(
    String query, {
    String? collection,
    int page = 1,
  });
  Future<Either<Failure, HadithPageData>> getCollectionPage(
    String collection,
    int page,
  );
  Future<Either<Failure, Hadith>> getByNumber(String collection, String number);
}
