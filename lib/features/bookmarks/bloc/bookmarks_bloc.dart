import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/ayat_model.dart';
import '../../../data/models/bookmark_model.dart';
import '../../../data/models/surah_model.dart';

sealed class BookmarksEvent extends Equatable {
  const BookmarksEvent();
  @override
  List<Object?> get props => [];
}

class ToggleBookmarkAyatEvent extends BookmarksEvent {
  const ToggleBookmarkAyatEvent({required this.surah, required this.ayat});
  final SurahModel surah;
  final AyatModel ayat;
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

class BookmarksState extends Equatable {
  const BookmarksState({
    this.items = const [],
    this.selectedCollection = 'All',
  });

  final List<BookmarkModel> items;
  final String selectedCollection;

  List<String> get collections {
    final set = {'All', ...items.map((e) => e.collectionName)};
    return set.toList();
  }

  List<BookmarkModel> get filteredItems => selectedCollection == 'All'
      ? items
      : items.where((e) => e.collectionName == selectedCollection).toList();

  bool isBookmarked(int surahId, int ayatNumber) =>
      items.any((e) => e.surahId == surahId && e.ayatNumber == ayatNumber);

  BookmarksState copyWith({
    List<BookmarkModel>? items,
    String? selectedCollection,
  }) => BookmarksState(
    items: items ?? this.items,
    selectedCollection: selectedCollection ?? this.selectedCollection,
  );

  @override
  List<Object?> get props => [items, selectedCollection];
}

class BookmarksBloc extends Bloc<BookmarksEvent, BookmarksState> {
  BookmarksBloc()
    : super(BookmarksState(items: QuranDummyData.initialBookmarks)) {
    on<ToggleBookmarkAyatEvent>(_onToggle);
    on<RemoveBookmarkEvent>(_onRemove);
    on<UpdateBookmarkNoteEvent>(_onUpdateNote);
    on<FilterBookmarksCollectionEvent>(_onFilterCollection);
  }

  void _onToggle(ToggleBookmarkAyatEvent event, Emitter<BookmarksState> emit) {
    final exists = state.items.any(
      (b) =>
          b.surahId == event.surah.id && b.ayatNumber == event.ayat.ayatNumber,
    );
    if (exists) {
      final updated = state.items
          .where(
            (b) =>
                !(b.surahId == event.surah.id &&
                    b.ayatNumber == event.ayat.ayatNumber),
          )
          .toList();
      emit(state.copyWith(items: updated));
    } else {
      final newItem = BookmarkModel(
        id: 'bm_${event.surah.id}_${event.ayat.ayatNumber}',
        surahId: event.surah.id,
        surahName: event.surah.nameEnglish,
        ayatNumber: event.ayat.ayatNumber,
        arabicSnippet: event.ayat.arabicText,
        translationSnippet: event.ayat.englishTranslation,
        createdAt: DateTime.now(),
      );
      emit(state.copyWith(items: [newItem, ...state.items]));
    }
  }

  void _onRemove(RemoveBookmarkEvent event, Emitter<BookmarksState> emit) {
    emit(
      state.copyWith(
        items: state.items.where((b) => b.id != event.id).toList(),
      ),
    );
  }

  void _onUpdateNote(
    UpdateBookmarkNoteEvent event,
    Emitter<BookmarksState> emit,
  ) {
    emit(
      state.copyWith(
        items: state.items
            .map((b) => b.id == event.id ? b.copyWith(note: event.note) : b)
            .toList(),
      ),
    );
  }

  void _onFilterCollection(
    FilterBookmarksCollectionEvent event,
    Emitter<BookmarksState> emit,
  ) {
    emit(state.copyWith(selectedCollection: event.collection));
  }
}
