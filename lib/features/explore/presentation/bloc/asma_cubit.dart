// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/asma_name_entity.dart';
import '../../domain/usecases/get_asma_names.dart';
import '../../domain/usecases/get_daily_asma_names.dart';
import '../../domain/usecases/search_asma_names.dart';
import 'islamic_content_status.dart';

class AsmaState extends Equatable {
  const AsmaState({
    this.query = '',
    this.today = false,
    this.status = ContentStatus.loading,
    this.names = const [],
    this.error,
  });

  final String query;
  final bool today;
  final ContentStatus status;
  final List<AsmaName> names;
  final String? error;

  bool get isAll => !today && query.isEmpty;

  AsmaState copyWith({
    String? query,
    bool? today,
    ContentStatus? status,
    List<AsmaName>? names,
    String? error,
  }) => AsmaState(
    query: query ?? this.query,
    today: today ?? this.today,
    status: status ?? this.status,
    names: names ?? this.names,
    error: error,
  );

  @override
  List<Object?> get props => [query, today, status, names, error];
}

class AsmaCubit extends Cubit<AsmaState> {
  AsmaCubit({
    required GetAsmaNames getAll,
    required SearchAsmaNames search,
    required GetDailyAsmaNames getDaily,
    DateTime Function()? clock,
  }) : _getAll = getAll,
       _search = search,
       _getDaily = getDaily,
       _clock = clock ?? DateTime.now,
       super(const AsmaState()) {
    _load();
  }

  final GetAsmaNames _getAll;
  final SearchAsmaNames _search;
  final GetDailyAsmaNames _getDaily;
  final DateTime Function() _clock;

  Timer? _debounce;
  int _request = 0;

  void queryChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () => submitQuery(text));
  }

  void submitQuery(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q == state.query && !state.today) return;
    emit(state.copyWith(query: q, today: false, status: ContentStatus.loading));
    _load();
  }

  void showAll() {
    _debounce?.cancel();
    emit(
      state.copyWith(query: '', today: false, status: ContentStatus.loading),
    );
    _load();
  }

  void showToday() {
    _debounce?.cancel();
    emit(state.copyWith(query: '', today: true, status: ContentStatus.loading));
    _load();
  }

  void retry() {
    emit(state.copyWith(status: ContentStatus.loading));
    _load();
  }

  Future<void> _load() async {
    final id = ++_request;
    final s = state;
    final result = s.query.isNotEmpty
        ? await _search(s.query)
        : s.today
        ? await _getDaily(_clock().weekday)
        : await _getAll(const NoParams());
    if (isClosed || id != _request) return;
    result.fold(
      (f) =>
          emit(state.copyWith(status: ContentStatus.error, error: f.message)),
      (names) => emit(
        state.copyWith(
          names: names,
          status: names.isEmpty ? ContentStatus.empty : ContentStatus.success,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
