part of 'quran_library_bloc.dart';

enum SurahFilter { all, makki, madani, favorites, downloaded, recent }

class QuranLibraryState extends Equatable {
  const QuranLibraryState({
    this.isLoading = false,
    this.allSurahs = const [],
    this.filteredSurahs = const [],
    this.favoriteSurahIds = const {},
    this.downloadedSurahIds = const {},
    this.recentSurahIds = const [],
    this.activeFilter = SurahFilter.all,
    this.searchQuery = '',
    this.error,
  });

  final bool isLoading;
  final List<SurahEntity> allSurahs;
  final List<SurahEntity> filteredSurahs;
  final Set<int> favoriteSurahIds;
  final Set<int> downloadedSurahIds;
  final List<int> recentSurahIds;
  final SurahFilter activeFilter;
  final String searchQuery;
  final String? error;

  /// Surah lookup shared by every feature (available from the first frame
  /// because the bloc is seeded with bundled surahs). O(1) for ordered lists.
  SurahEntity? surahById(int id) {
    final idx = id - 1;
    if (idx >= 0 && idx < allSurahs.length && allSurahs[idx].id == id) {
      return allSurahs[idx];
    }
    for (final s in allSurahs) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<SurahEntity> get featuredSurahs =>
      allSurahs.where((s) => s.isFeatured).toList();

  int get makkiCount =>
      allSurahs.where((s) => s.revelationType == RevelationType.makki).length;

  int get madaniCount => allSurahs.length - makkiCount;

  QuranLibraryState copyWith({
    bool? isLoading,
    List<SurahEntity>? allSurahs,
    List<SurahEntity>? filteredSurahs,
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
