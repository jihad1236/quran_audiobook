// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/usecases/get_dua_categories.dart';
import '../../domain/usecases/get_dua_category_duas.dart';
import '../../domain/usecases/get_random_dua.dart';
import '../../domain/usecases/search_duas.dart';
import 'islamic_content_status.dart';

const Object _keep = Object();

class DuaState extends Equatable {
  const DuaState({
    this.categories = const [],
    this.category,
    this.query = '',
    this.status = ContentStatus.loading,
    this.items = const [],
    this.error,
  });

  final List<DuaCategory> categories;

  /// null = random dua.
  final String? category;
  final String query;
  final ContentStatus status;
  final List<Dua> items;
  final String? error;

  DuaState copyWith({
    List<DuaCategory>? categories,
    Object? category = _keep,
    String? query,
    ContentStatus? status,
    List<Dua>? items,
    String? error,
  }) => DuaState(
    categories: categories ?? this.categories,
    category: identical(category, _keep) ? this.category : category as String?,
    query: query ?? this.query,
    status: status ?? this.status,
    items: items ?? this.items,
    error: error,
  );

  @override
  List<Object?> get props => [
    categories,
    category,
    query,
    status,
    items,
    error,
  ];
}

class DuaCubit extends Cubit<DuaState> {
  DuaCubit({
    required GetDuaCategories getCategories,
    required GetRandomDua getRandom,
    required SearchDuas search,
    required GetDuaCategoryDuas getCategoryDuas,
  }) : _getCategories = getCategories,
       _getRandom = getRandom,
       _search = search,
       _getCategoryDuas = getCategoryDuas,
       super(const DuaState()) {
    _loadCategories();
    _loadList();
  }

  final GetDuaCategories _getCategories;
  final GetRandomDua _getRandom;
  final SearchDuas _search;
  final GetDuaCategoryDuas _getCategoryDuas;

  Timer? _debounce;
  int _request = 0;

  Future<void> _loadCategories() async {
    final result = await _getCategories(const NoParams());
    if (isClosed) return;
    result.fold((_) {}, (c) => emit(state.copyWith(categories: c)));
  }

  void queryChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () => submitQuery(text));
  }

  void submitQuery(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q == state.query) return;
    emit(state.copyWith(query: q, status: ContentStatus.loading));
    _loadList();
  }

  /// Choosing a category (or Random) clears any search, as before.
  void selectCategory(String? id) {
    _debounce?.cancel();
    emit(
      state.copyWith(category: id, query: '', status: ContentStatus.loading),
    );
    _loadList();
  }

  void retry() {
    if (state.categories.isEmpty) _loadCategories();
    emit(state.copyWith(status: ContentStatus.loading));
    _loadList();
  }

  Future<void> _loadList() async {
    final id = ++_request;
    final s = state;
    final result = s.query.isNotEmpty
        ? await _search(s.query)
        : s.category == null
        ? (await _getRandom(const NoParams())).map((d) => [d])
        : await _getCategoryDuas(s.category!);
    if (isClosed || id != _request) return;
    result.fold(
      (f) =>
          emit(state.copyWith(status: ContentStatus.error, error: f.message)),
      (items) => emit(
        state.copyWith(
          items: items,
          status: items.isEmpty ? ContentStatus.empty : ContentStatus.success,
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
