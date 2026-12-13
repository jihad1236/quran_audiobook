part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

/// The text field changed. Debounced inside the bloc.
class ExecuteSearchEvent extends SearchEvent {
  const ExecuteSearchEvent(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}
