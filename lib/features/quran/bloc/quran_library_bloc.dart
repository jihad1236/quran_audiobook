import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/surah_model.dart';
import '../../../data/repositories/quran_repository.dart';

enum SurahFilter { all, makki, madani, favorites, downloaded, recent }

sealed class QuranLibraryEvent extends Equatable {
  const QuranLibraryEvent();
  @override
  List<Object?> get props => [];
}

class LoadSurahsEvent extends QuranLibraryEvent {
  const LoadSurahsEvent();
}

class SearchSurahsEvent extends QuranLibraryEvent {
  const SearchSurahsEvent(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class FilterSurahsEvent extends QuranLibraryEvent {
  const FilterSurahsEvent(this.filter);
  final SurahFilter filter;
  @override
  List<Object?> get props => [filter];
}

class ToggleFavoriteSurahEvent extends QuranLibraryEvent {
  const ToggleFavoriteSurahEvent(this.surahId);
  final int surahId;
  @override
  List<Object?> get props => [surahId];
}

class MarkSurahRecentEvent extends QuranLibraryEvent {
  const MarkSurahRecentEvent(this.surahId);
  final int surahId;
  @override
  List<Object?> get props => [surahId];
}

class QuranLibraryState extends Equatable {
  const QuranLibraryState({
    this.isLoading = false,
    this.allSurahs = const [],
    this.filteredSurahs = const [],
    this.favoriteSurahIds = const {1, 18, 36, 55, 67, 112},
    this.downloadedSurahIds = const {1, 36},
    this.recentSurahIds = const [1, 55, 18],
    this.activeFilter = SurahFilter.all,
    this.searchQuery = '',
    this.error,
  });

  final bool isLoading;
  final List<SurahModel> allSurahs;
  final List<SurahModel> filteredSurahs;
  final Set<int> favoriteSurahIds;
  final Set<int> downloadedSurahIds;
  final List<int> recentSurahIds;
  final SurahFilter activeFilter;
  final String searchQuery;
  final String? error;

  List<SurahModel> get featuredSurahs =>
      allSurahs.where((s) => s.isFeatured).toList();

  QuranLibraryState copyWith({
    bool? isLoading,
    List<SurahModel>? allSurahs,
    List<SurahModel>? filteredSurahs,
    Set<int>? favoriteSurahIds,
    Set<int>? downloadedSurahIds,
    List<int>? recentSurahIds,
    SurahFilter? activeFilter,
    String? searchQuery,
    String? error,
  }) => QuranLibraryState(
    isLoading: isLoading ?? this.isLoading,
    allSurahs: allSurahs ?? this.allSurahs,
    filteredSurahs: filteredSurahs ?? this.filteredSurahs,
    favoriteSurahIds: favoriteSurahIds ?? this.favoriteSurahIds,
    downloadedSurahIds: downloadedSurahIds ?? this.downloadedSurahIds,
    recentSurahIds: recentSurahIds ?? this.recentSurahIds,
    activeFilter: activeFilter ?? this.activeFilter,
    searchQuery: searchQuery ?? this.searchQuery,
    error: error,
  );

  @override
  List<Object?> get props => [
    isLoading,
    allSurahs,
    filteredSurahs,
    favoriteSurahIds,
    downloadedSurahIds,
    recentSurahIds,
    activeFilter,
    searchQuery,
    error,
  ];
}

class QuranLibraryBloc extends Bloc<QuranLibraryEvent, QuranLibraryState> {
  QuranLibraryBloc({required QuranRepository repository})
    : _repository = repository,
      super(const QuranLibraryState()) {
    on<LoadSurahsEvent>(_onLoad);
    on<SearchSurahsEvent>(_onSearch);
    on<FilterSurahsEvent>(_onFilter);
    on<ToggleFavoriteSurahEvent>(_onToggleFavorite);
    on<MarkSurahRecentEvent>(_onMarkRecent);
  }

  final QuranRepository _repository;

  Future<void> _onLoad(
    LoadSurahsEvent event,
    Emitter<QuranLibraryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final surahs = await _repository.fetchSurahs();
      emit(
        state.copyWith(
          isLoading: false,
          allSurahs: surahs,
          filteredSurahs: _applyFilters(
            surahs,
            state.activeFilter,
            state.searchQuery,
            state.favoriteSurahIds,
            state.downloadedSurahIds,
            state.recentSurahIds,
          ),
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void _onSearch(SearchSurahsEvent event, Emitter<QuranLibraryState> emit) {
    emit(
      state.copyWith(
        searchQuery: event.query,
        filteredSurahs: _applyFilters(
          state.allSurahs,
          state.activeFilter,
          event.query,
          state.favoriteSurahIds,
          state.downloadedSurahIds,
          state.recentSurahIds,
        ),
      ),
    );
  }

  void _onFilter(FilterSurahsEvent event, Emitter<QuranLibraryState> emit) {
    emit(
      state.copyWith(
        activeFilter: event.filter,
        filteredSurahs: _applyFilters(
          state.allSurahs,
          event.filter,
          state.searchQuery,
          state.favoriteSurahIds,
          state.downloadedSurahIds,
          state.recentSurahIds,
        ),
      ),
    );
  }

  void _onToggleFavorite(
    ToggleFavoriteSurahEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    final updated = Set<int>.from(state.favoriteSurahIds);
    if (!updated.add(event.surahId)) {
      updated.remove(event.surahId);
    }
    emit(
      state.copyWith(
        favoriteSurahIds: updated,
        filteredSurahs: _applyFilters(
          state.allSurahs,
          state.activeFilter,
          state.searchQuery,
          updated,
          state.downloadedSurahIds,
          state.recentSurahIds,
        ),
      ),
    );
  }

  void _onMarkRecent(
    MarkSurahRecentEvent event,
    Emitter<QuranLibraryState> emit,
  ) {
    final updated = [
      event.surahId,
      ...state.recentSurahIds.where((id) => id != event.surahId),
    ].take(10).toList();
    emit(state.copyWith(recentSurahIds: updated));
  }

  List<SurahModel> _applyFilters(
    List<SurahModel> all,
    SurahFilter filter,
    String query,
    Set<int> favorites,
    Set<int> downloaded,
    List<int> recent,
  ) {
    final q = query.trim().toLowerCase();
    return all.where((surah) {
      final matchesFilter = switch (filter) {
        SurahFilter.all => true,
        SurahFilter.makki => surah.revelationType == RevelationType.makki,
        SurahFilter.madani => surah.revelationType == RevelationType.madani,
        SurahFilter.favorites => favorites.contains(surah.id),
        SurahFilter.downloaded => downloaded.contains(surah.id),
        SurahFilter.recent => recent.contains(surah.id),
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return surah.nameEnglish.toLowerCase().contains(q) ||
          surah.nameBangla.toLowerCase().contains(q) ||
          surah.nameArabic.contains(query.trim()) ||
          surah.id.toString() == q;
    }).toList();
  }
}
