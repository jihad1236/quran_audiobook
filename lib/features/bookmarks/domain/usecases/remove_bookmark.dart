import '../entities/bookmark_entity.dart';

class RemoveBookmark {
  const RemoveBookmark();

  List<BookmarkEntity> call(List<BookmarkEntity> current, String id) =>
      current.where((b) => b.id != id).toList();
}
