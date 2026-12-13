import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../quran/domain/entities/ayat_entity.dart';
import '../../../../quran/domain/usecases/search_ayats.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required this._searchAyats,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const SearchState()) {
    on<ExecuteSearchEvent>(_onSearch);
  }

  final SearchAyats _searchAyats;
  final Duration debounce;

  // Handlers run concurrently; only the latest keystroke may fire a request
  // and publish results (hand-written "restartable").
  int _latest = 0;

  Future<void> _onSearch(
    ExecuteSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    final token = ++_latest;
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(state.copyWith(query: event.query, isLoading: true));
    await Future<void>.delayed(debounce);
    if (token != _latest || emit.isDone) return;
    final result = await _searchAyats(query);
    if (token != _latest || emit.isDone) return;
    result.fold(
      (f) => emit(
        SearchState(query: event.query, results: const [], error: f.message),
      ),
      (results) => emit(SearchState(query: event.query, results: results)),
    );
  }
}
