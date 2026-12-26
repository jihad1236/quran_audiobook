part of 'quran_library_bloc.dart';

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

/// Keeps the "Downloaded" filter in sync with the downloads feature.
class SyncDownloadedSurahsEvent extends QuranLibraryEvent {
  const SyncDownloadedSurahsEvent(this.surahIds);
  final Set<int> surahIds;
  @override
  List<Object?> get props => [surahIds];
}

/// Reads favorites and recents again after the account changed.
class ReloadLibraryPrefsEvent extends QuranLibraryEvent {
  const ReloadLibraryPrefsEvent();
}
