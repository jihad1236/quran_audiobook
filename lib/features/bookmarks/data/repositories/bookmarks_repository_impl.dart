import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../../domain/repositories/bookmarks_repository.dart';
import '../datasources/bookmarks_local_datasource.dart';

class BookmarksRepositoryImpl implements BookmarksRepository {
  const BookmarksRepositoryImpl(this._local);

  final BookmarksLocalDataSource _local;

  @override
  Either<Failure, List<BookmarkEntity>> getBookmarks() {
    try {
      return Right(_local.read());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveBookmarks(
    List<BookmarkEntity> items,
  ) async {
    try {
      await _local.write(items);
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
