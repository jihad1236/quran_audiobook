import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/bookmark_entity.dart';

abstract interface class BookmarksRepository {
  /// Synchronous read so the UI has data on the first frame.
  Either<Failure, List<BookmarkEntity>> getBookmarks();

  Future<Either<Failure, Unit>> saveBookmarks(List<BookmarkEntity> items);
}
