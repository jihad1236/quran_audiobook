// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/hadith_entity.dart';
import '../../domain/usecases/get_hadith_collection_page.dart';
import '../../domain/usecases/get_hadith_collections.dart';
import '../../domain/usecases/get_random_hadith.dart';
import '../../domain/usecases/search_hadith.dart';
import 'islamic_content_status.dart';

const Object _keep = Object();

class HadithState extends Equatable {
  const HadithState({
    this.collections = const [],
    this.collection,
    this.query = '',
    this.page = 1,
    this.status = ContentStatus.loading,
    this.items = const [],
    this.error,
  });

  final List<HadithCollection> collections;

  /// null = "Random" (or search across all collections).
  final String? collection;
  final String query;
  final int page;
  final ContentStatus status;
  final List<Hadith> items;
  final String? error;

  bool get showPager => query.isEmpty && collection != null;
  bool get showAnother => query.isEmpty && collection == null;

  HadithState copyWith({
    List<HadithCollection>? collections,
    Object? collection = _keep,
    String? query,
    int? page,
    ContentStatus? status,
    List<Hadith>? items,
    String? error,
  }) => HadithState(
    collections: collections ?? this.collections,
    collection: identical(collection, _keep)
        ? this.collection
        : collection as String?,
    query: query ?? this.query,
    page: page ?? this.page,
    status: status ?? this.status,
    items: items ?? this.items,
    error: error,
  );

  @override
  List<Object?> get props => [
    collections,
    collection,
    query,
    page,
    status,
    items,
    error,
  ];
}

class HadithCubit extends Cubit<HadithState> {
  HadithCubit({
    required GetHadithCollections getCollections,
    required GetRandomHadith getRandom,
    required SearchHadith search,
    required GetHadithCollectionPage getCollectionPage,
  }) : _getCollections = getCollections,
       _getRandom = getRandom,
       _search = search,
       _getCollectionPage = getCollectionPage,
       super(const HadithState()) {
    _loadCollections();
    _loadList();
  }

  final GetHadithCollections _getCollections;
  final GetRandomHadith _getRandom;
  final SearchHadith _search;
  final GetHadithCollectionPage _getCollectionPage;

  Timer? _debounce;
  int _request = 0;

  Future<void> _loadCollections() async {
    final result = await _getCollections(const NoParams());
    if (isClosed) return;
    result.fold((_) {}, (c) => emit(state.copyWith(collections: c)));
  }

  /// As-you-type search (debounced).
  void queryChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () => submitQuery(text));
  }

  void submitQuery(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q == state.query) return;
    emit(state.copyWith(query: q, page: 1, status: ContentStatus.loading));
    _loadList();
  }

  void selectCollection(String? key) {
    if (key == state.collection) return;
    emit(
      state.copyWith(collection: key, page: 1, status: ContentStatus.loading),
    );
    _loadList();
  }

  void nextPage() => _goToPage(state.page + 1);

  void previousPage() {
    if (state.page > 1) _goToPage(state.page - 1);
  }

  void _goToPage(int page) {
    emit(state.copyWith(page: page, status: ContentStatus.loading));
    _loadList();
  }

  /// New random hadith.
  void another() {
    emit(state.copyWith(status: ContentStatus.loading));
    _loadList();
  }

  void retry() {
    if (state.collections.isEmpty) _loadCollections();
    emit(state.copyWith(status: ContentStatus.loading));
    _loadList();
  }

  Future<void> _loadList() async {
    final id = ++_request;
    final s = state;
    final result = s.query.isNotEmpty
        ? await _search(SearchHadithParams(s.query, collection: s.collection))
        : s.collection == null
        ? (await _getRandom(const NoParams())).map((h) => [h])
        : await _getCollectionPage(
            HadithCollectionPageParams(s.collection!, s.page),
          );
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
