import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/surah_entity.dart';
import '../../../domain/usecases/get_surahs.dart';
import '../../../domain/usecases/library_prefs_usecases.dart';

part 'quran_library_event.dart';
part 'quran_library_state.dart';

class QuranLibraryBloc extends Bloc<QuranLibraryEvent, QuranLibraryState> {
  QuranLibraryBloc({
    required this._getSurahs,
    required LoadLibraryPrefs loadPrefs,
    required this._saveFavorites,
    required this._saveRecents,
    List<SurahEntity> initialSurahs = const [],
  }) : _loadPrefs = loadPrefs,
       super(_initial(loadPrefs, initialSurahs)) {
    on<ReloadLibraryPrefsEvent>(_onReloadPrefs);
    on<LoadSurahsEvent>(_onLoad);
    on<SearchSurahsEvent>(_onSearch);
    on<FilterSurahsEvent>(_onFilter);
    on<ToggleFavoriteSurahEvent>(_onToggleFavorite);
    on<MarkSurahRecentEvent>(_onMarkRecent);
    on<SyncDownloadedSurahsEvent>(_onSyncDownloaded);
  }

  final GetSurahs _getSurahs;
  final LoadLibraryPrefs _loadPrefs;
  final SaveFavoriteSurahs _saveFavorites;
  final SaveRecentSurahs _saveRecents;

  static QuranLibraryState _initial(
    LoadLibraryPrefs loadPrefs,
    List<SurahEntity> initialSurahs,
  ) {
    final prefs = loadPrefs();
    return QuranLibraryState(
      allSurahs: initialSurahs,
      filteredSurahs: initialSurahs,
      favoriteSurahIds: prefs.favorites,
      recentSurahIds: prefs.recents,
    );
  }

  void _onReloadPrefs(
    ReloadLibraryPrefsEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    final prefs = _loadPrefs();
    emit(
      state.copyWith(
        favoriteSurahIds: prefs.favorites,
        recentSurahIds: prefs.recents,
        filteredSurahs: _applyFilters(
          state.allSurahs,
          favorites: prefs.favorites,
          recent: prefs.recents,
        ),
      ),
    );
  }

  Future<void> _onLoad(
    LoadSurahsEvent event,
    Emitter<QuranLibraryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await _getSurahs(const NoParams());
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (surahs) => emit(
        state.copyWith(
          isLoading: false,
          allSurahs: surahs,
          filteredSurahs: _applyFilters(surahs),
        ),
      ),
    );
  }

  void _onSearch(SearchSurahsEvent event, Emitter<QuranLibraryState> emit) {
    emit(
      state.copyWith(
        searchQuery: event.query,
        filteredSurahs: _applyFilters(state.allSurahs, query: event.query),
      ),
    );
  }

  void _onFilter(FilterSurahsEvent event, Emitter<QuranLibraryState> emit) {
    emit(
      state.copyWith(
        activeFilter: event.filter,
        filteredSurahs: _applyFilters(state.allSurahs, filter: event.filter),
      ),
    );
  }

  void _onToggleFavorite(
    ToggleFavoriteSurahEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    final updated = Set<int>.from(state.favoriteSurahIds);
    if (!updated.add(event.surahId)) updated.remove(event.surahId);
    emit(
      state.copyWith(
        favoriteSurahIds: updated,
        filteredSurahs: _applyFilters(state.allSurahs, favorites: updated),
      ),
    );
    _saveFavorites(updated);
  }

  void _onMarkRecent(
    MarkSurahRecentEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    final updated = [
      event.surahId,
      ...state.recentSurahIds.where((id) => id != event.surahId),
    ].take(10).toList();
    emit(
      state.copyWith(
        recentSurahIds: updated,
        filteredSurahs: _applyFilters(state.allSurahs, recent: updated),
      ),
    );
    _saveRecents(updated);
  }

  void _onSyncDownloaded(
    SyncDownloadedSurahsEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    if (event.surahIds.length == state.downloadedSurahIds.length &&
        event.surahIds.containsAll(state.downloadedSurahIds)) {
      return;
    }
    emit(
      state.copyWith(
        downloadedSurahIds: event.surahIds,
        filteredSurahs: _applyFilters(
          state.allSurahs,
          downloaded: event.surahIds,
        ),
      ),
    );
  }

  /// Filters [all] using the current state, overridden by any named argument
  /// that is about to change.
  List<SurahEntity> _applyFilters(
    List<SurahEntity> all, {
    SurahFilter? filter,
    String? query,
    Set<int>? favorites,
    Set<int>? downloaded,
    List<int>? recent,
  }) {
    final activeFilter = filter ?? state.activeFilter;
    final rawQuery = (query ?? state.searchQuery).trim();
    final q = rawQuery.toLowerCase();
    final fav = favorites ?? state.favoriteSurahIds;
    final dl = downloaded ?? state.downloadedSurahIds;
    final rec = recent ?? state.recentSurahIds;
    return all
        .where((surah) {
          final matchesFilter = switch (activeFilter) {
            SurahFilter.all => true,
            SurahFilter.makki => surah.revelationType == RevelationType.makki,
            SurahFilter.madani => surah.revelationType == RevelationType.madani,
            SurahFilter.favorites => fav.contains(surah.id),
            SurahFilter.downloaded => dl.contains(surah.id),
            SurahFilter.recent => rec.contains(surah.id),
          };
          if (!matchesFilter) return false;
          if (q.isEmpty) return true;
          return surah.nameEnglish.toLowerCase().contains(q) ||
              surah.nameBangla.toLowerCase().contains(q) ||
              surah.nameArabic.contains(rawQuery) ||
              surah.id.toString() == q;
        })
        .toList(growable: false);
  }
}
