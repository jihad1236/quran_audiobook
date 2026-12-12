import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/ayat_model.dart';
import '../../../data/repositories/quran_repository.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class ExecuteSearchEvent extends SearchEvent {
  const ExecuteSearchEvent(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
  });

  final String query;
  final List<AyatModel> results;
  final bool isLoading;

  SearchState copyWith({
    String? query,
    List<AyatModel>? results,
    bool? isLoading,
  }) => SearchState(
    query: query ?? this.query,
    results: results ?? this.results,
    isLoading: isLoading ?? this.isLoading,
  );

  @override
  List<Object?> get props => [query, results, isLoading];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({required QuranRepository repository})
    : _repository = repository,
      super(const SearchState()) {
    on<ExecuteSearchEvent>(_onSearch);
  }

  final QuranRepository _repository;

  Future<void> _onSearch(
    ExecuteSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(state.copyWith(query: event.query, isLoading: true));
    final results = await _repository.searchAyats(event.query);
    emit(state.copyWith(results: results, isLoading: false));
  }
}
