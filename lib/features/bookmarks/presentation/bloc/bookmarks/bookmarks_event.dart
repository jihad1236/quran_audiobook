part of 'bookmarks_bloc.dart';

sealed class BookmarksEvent extends Equatable {
  const BookmarksEvent();
  @override
  List<Object?> get props => [];
}

class ToggleBookmarkAyatEvent extends BookmarksEvent {
  const ToggleBookmarkAyatEvent({required this.surah, required this.ayat});
  final SurahEntity surah;
  final AyatEntity ayat;
  @override
  List<Object?> get props => [surah, ayat];
}

class RemoveBookmarkEvent extends BookmarksEvent {
  const RemoveBookmarkEvent(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class UpdateBookmarkNoteEvent extends BookmarksEvent {
  const UpdateBookmarkNoteEvent(this.id, this.note);
  final String id;
  final String note;
  @override
  List<Object?> get props => [id, note];
}

class FilterBookmarksCollectionEvent extends BookmarksEvent {
  const FilterBookmarksCollectionEvent(this.collection);
  final String collection;
  @override
  List<Object?> get props => [collection];
}

/// Reads storage again after the account changed.
class ReloadBookmarksEvent extends BookmarksEvent {
  const ReloadBookmarksEvent();
}
