import '../../domain/entities/similar_verse_entity.dart';

class SimilarVerseModel extends SimilarVerseEntity {
  const SimilarVerseModel({
    required super.verseKey,
    required super.arabic,
    required super.translation,
  });

  /// Items are usually maps, but the API may also return plain strings.
  factory SimilarVerseModel.fromJson(dynamic v) {
    if (v is Map) {
      return SimilarVerseModel(
        verseKey: '${v['verse_key'] ?? ''}',
        arabic: '${v['arabic'] ?? ''}',
        translation: '${v['english'] ?? v['translation'] ?? ''}',
      );
    }
    return SimilarVerseModel(verseKey: '', arabic: '', translation: '$v');
  }
}
