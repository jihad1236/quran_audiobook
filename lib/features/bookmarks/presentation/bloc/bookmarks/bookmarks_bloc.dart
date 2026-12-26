import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/logger.dart';
import '../../../../quran/domain/entities/ayat_entity.dart';
import '../../../../quran/domain/entities/surah_entity.dart';
import '../../../domain/entities/bookmark_entity.dart';
import '../../../domain/usecases/get_bookmarks.dart';
import '../../../domain/usecases/remove_bookmark.dart';
import '../../../domain/usecases/save_bookmarks.dart';
import '../../../domain/usecases/toggle_bookmark.dart';
import '../../../domain/usecases/update_bookmark_note.dart';

part 'bookmarks_event.dart';
part 'bookmarks_state.dart';

class BookmarksBloc extends Bloc<BookmarksEvent, BookmarksState> {
  BookmarksBloc({
    required GetBookmarks getBookmarks,
    required ToggleBookmark toggleBookmark,
    required RemoveBookmark removeBookmark,
    required UpdateBookmarkNote updateBookmarkNote,
    required SaveBookmarks saveBookmarks,
  }) : _get = getBookmarks,
       _toggle = toggleBookmark,
       _remove = removeBookmark,
       _updateNote = updateBookmarkNote,
       _save = saveBookmarks,
       super(
         BookmarksState.fromItems(
           getBookmarks().fold((_) => const [], (items) => items),
         ),
       ) {
    on<ReloadBookmarksEvent>(
      (_, emit) => emit(
        state.copyWith(items: _get().fold((_) => const [], (items) => items)),
      ),
    );
    on<ToggleBookmarkAyatEvent>(_onToggle);
    on<RemoveBookmarkEvent>(_onRemove);
    on<UpdateBookmarkNoteEvent>(_onUpdateNote);
    on<FilterBookmarksCollectionEvent>(_onFilterCollection);
  }

  final GetBookmarks _get;
  final ToggleBookmark _toggle;
  final RemoveBookmark _remove;
  final UpdateBookmarkNote _updateNote;
  final SaveBookmarks _save;

  void _onToggle(ToggleBookmarkAyatEvent event, Emitter<BookmarksState> emit) {
    _apply(
      emit,
      _toggle(
        ToggleBookmarkParams(
          current: state.items,
          surahId: event.surah.id,
          surahName: event.surah.nameEnglish,
          ayatNumber: event.ayat.ayatNumber,
          arabicText: event.ayat.arabicText,
          translation: event.ayat.englishTranslation,
        ),
      ),
    );
  }

  void _onRemove(RemoveBookmarkEvent event, Emitter<BookmarksState> emit) =>
      _apply(emit, _remove(state.items, event.id));

  void _onUpdateNote(
    UpdateBookmarkNoteEvent event,
    Emitter<BookmarksState> emit,
  ) => _apply(emit, _updateNote(state.items, event.id, event.note));

  void _onFilterCollection(
    FilterBookmarksCollectionEvent event,
    Emitter<BookmarksState> emit,
  ) => emit(state.copyWith(selectedCollection: event.collection));

  /// Emits immediately, then persists fire-and-forget (failures are logged).
  void _apply(Emitter<BookmarksState> emit, List<BookmarkEntity> items) {
    emit(state.copyWith(items: items));
    unawaited(
      _save(items).then(
        (r) =>
            r.fold((f) => logDebug('bookmarks save failed: ${f.message}'), (_) {
              // saved
            }),
      ),
    );
  }
}
