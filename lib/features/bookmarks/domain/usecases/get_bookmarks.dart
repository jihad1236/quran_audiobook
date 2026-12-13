import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/bookmark_entity.dart';
import '../repositories/bookmarks_repository.dart';

/// Synchronous load (local storage read) used at bloc creation.
class GetBookmarks {
  const GetBookmarks(this._repository);

  final BookmarksRepository _repository;

  Either<Failure, List<BookmarkEntity>> call() => _repository.getBookmarks();
}
