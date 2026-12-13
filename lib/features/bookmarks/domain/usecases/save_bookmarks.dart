import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/bookmark_entity.dart';
import '../repositories/bookmarks_repository.dart';

class SaveBookmarks implements UseCase<Unit, List<BookmarkEntity>> {
  const SaveBookmarks(this._repository);

  final BookmarksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(List<BookmarkEntity> params) =>
      _repository.saveBookmarks(params);
}
