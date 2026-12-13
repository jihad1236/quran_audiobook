part of 'bookmarks_bloc.dart';

class BookmarksState extends Equatable {
  const BookmarksState({
    this.items = const [],
    this.selectedCollection = 'All',
    this._bookmarkedKeys,
    this._favorites,
    this._withNotes,
  });

  factory BookmarksState.fromItems(
    List<BookmarkEntity> items, {
    String selectedCollection = 'All',
  }) {
    final keys = <int>{};
    final favs = <BookmarkEntity>[];
    final notes = <BookmarkEntity>[];
    for (final e in items) {
      keys.add(_key(e.surahId, e.ayatNumber));
      if (e.collectionName == 'Favorites') favs.add(e);
      if (e.note.isNotEmpty) notes.add(e);
    }
    return BookmarksState(
      items: items,
      selectedCollection: selectedCollection,
      bookmarkedKeys: keys,
      favorites: List.unmodifiable(favs),
      withNotes: List.unmodifiable(notes),
    );
  }

  static int _key(int surahId, int ayatNumber) => surahId * 1000 + ayatNumber;

  final List<BookmarkEntity> items;
  final String selectedCollection;
  final Set<int>? _bookmarkedKeys;
  final List<BookmarkEntity>? _favorites;
  final List<BookmarkEntity>? _withNotes;

  List<String> get collections =>
      {'All', ...items.map((e) => e.collectionName)}.toList(growable: false);

  List<BookmarkEntity> get filteredItems => selectedCollection == 'All'
      ? items
      : items
            .where((e) => e.collectionName == selectedCollection)
            .toList(growable: false);

  List<BookmarkEntity> get favorites =>
      _favorites ??
      items
          .where((e) => e.collectionName == 'Favorites')
          .toList(growable: false);

  List<BookmarkEntity> get withNotes =>
      _withNotes ??
      items.where((e) => e.note.isNotEmpty).toList(growable: false);

  bool isBookmarked(int surahId, int ayatNumber) {
    final keys = _bookmarkedKeys;
    if (keys != null) return keys.contains(_key(surahId, ayatNumber));
    return items.any((e) => e.surahId == surahId && e.ayatNumber == ayatNumber);
  }

  BookmarksState copyWith({
    List<BookmarkEntity>? items,
    String? selectedCollection,
  }) {
    if (items != null) {
      return BookmarksState.fromItems(
        items,
        selectedCollection: selectedCollection ?? this.selectedCollection,
      );
    }
    return BookmarksState(
      items: this.items,
      selectedCollection: selectedCollection ?? this.selectedCollection,
      bookmarkedKeys: _bookmarkedKeys,
      favorites: _favorites,
      withNotes: _withNotes,
    );
  }

  @override
  List<Object?> get props => [items, selectedCollection];
}
