import '../entities/bookmark_entity.dart';

class UpdateBookmarkNote {
  const UpdateBookmarkNote();

  List<BookmarkEntity> call(
    List<BookmarkEntity> current,
    String id,
    String note,
  ) => current.map((b) => b.id == id ? b.copyWith(note: note) : b).toList();
}
