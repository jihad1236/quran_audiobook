import '../entities/bookmark_entity.dart';

class ToggleBookmarkParams {
  const ToggleBookmarkParams({
    required this.current,
    required this.surahId,
    required this.surahName,
    required this.ayatNumber,
    required this.arabicText,
    required this.translation,
  });

  final List<BookmarkEntity> current;
  final int surahId;
  final String surahName;
  final int ayatNumber;
  final String arabicText;
  final String translation;
}

/// Adds the ayat bookmark when absent, removes it when present. Pure: returns
/// the new list (persisting is a separate use case).
class ToggleBookmark {
  const ToggleBookmark({this.clock = DateTime.now});

  final DateTime Function() clock;

  List<BookmarkEntity> call(ToggleBookmarkParams p) {
    final exists = p.current.any(
      (b) => b.surahId == p.surahId && b.ayatNumber == p.ayatNumber,
    );
    if (exists) {
      return p.current
          .where(
            (b) => !(b.surahId == p.surahId && b.ayatNumber == p.ayatNumber),
          )
          .toList();
    }
    return [
      BookmarkEntity(
        id: 'bm_${p.surahId}_${p.ayatNumber}',
        surahId: p.surahId,
        surahName: p.surahName,
        ayatNumber: p.ayatNumber,
        arabicSnippet: p.arabicText,
        translationSnippet: p.translation,
        createdAt: clock(),
      ),
      ...p.current,
    ];
  }
}
