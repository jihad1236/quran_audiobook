part of 'search_bloc.dart';

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
    this.error,
  });

  final String query;
  final List<AyatEntity> results;
  final bool isLoading;
  final String? error;

  SearchState copyWith({
    String? query,
    List<AyatEntity>? results,
    bool? isLoading,
    String? error,
  }) => SearchState(
    query: query ?? this.query,
    results: results ?? this.results,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );

  @override
  List<Object?> get props => [query, results, isLoading, error];
}
