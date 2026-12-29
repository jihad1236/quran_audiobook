// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/hadith_entity.dart';
import '../../domain/usecases/get_hadith_by_number.dart';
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
    this.total = 0,
    this.hasNext = false,
    this.loadingMore = false,
    this.loadMoreFailed = false,
    this.status = ContentStatus.loading,
    this.items = const [],
    this.error,
  });

  final List<HadithCollection> collections;

  /// null = "Random" (or search across all collections).
  final String? collection;
  final String query;

  /// Last page loaded into [items].
  final int page;
  final int total;
  final bool hasNext;
  final bool loadingMore;
  final bool loadMoreFailed;
  final ContentStatus status;
  final List<Hadith> items;
  final String? error;

  HadithCollection? get selected =>
      collections.where((c) => c.key == collection).firstOrNull;
  bool get showAnother => query.isEmpty && collection == null;

  HadithState copyWith({
    List<HadithCollection>? collections,
    Object? collection = _keep,
    String? query,
    int? page,
    int? total,
    bool? hasNext,
    bool? loadingMore,
    bool? loadMoreFailed,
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
    total: total ?? this.total,
    hasNext: hasNext ?? this.hasNext,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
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
    total,
    hasNext,
    loadingMore,
    loadMoreFailed,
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
    required GetHadithByNumber getByNumber,
  }) : _getCollections = getCollections,
       _getRandom = getRandom,
       _search = search,
       _getCollectionPage = getCollectionPage,
       _getByNumber = getByNumber,
       super(const HadithState()) {
    _loadCollections();
    _loadList();
  }

  final GetHadithCollections _getCollections;
  final GetRandomHadith _getRandom;
  final SearchHadith _search;
  final GetHadithCollectionPage _getCollectionPage;
  final GetHadithByNumber _getByNumber;

  static final _hadithNumber = RegExp(r'^\d+(\.\d+)?$');
  static final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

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
    var q = text.trim();
    // The search endpoint accepts 2-100 characters.
    if (q.runes.length > 100) q = String.fromCharCodes(q.runes.take(100));
    final isNumber = state.collection != null && _hadithNumber.hasMatch(q);
    if (q.runes.length < 2 && !isNumber) q = '';
    if (q == state.query) return;
    emit(state.copyWith(query: q));
    _loadList();
  }

  void selectCollection(String? key) {
    if (key == state.collection) return;
    var q = state.query;
    // A one-digit number is only meaningful inside a collection.
    if (key == null && q.length < 2) q = '';
    emit(state.copyWith(collection: key, query: q));
    _loadList();
  }

  /// New random hadith.
  void another() => _loadList();

  void retry() {
    if (state.collections.isEmpty) _loadCollections();
    _loadList();
  }

  /// Appends the next page. Safe to call repeatedly while scrolling.
  Future<void> loadMore() async {
    final s = state;
    if (s.status != ContentStatus.success || !s.hasNext || s.loadingMore) {
      return;
    }
    final id = _request;
    emit(s.copyWith(loadingMore: true, loadMoreFailed: false));
    final result = await _fetchPage(s.page + 1);
    if (isClosed || id != _request) return;
    result.fold(
      (_) => emit(state.copyWith(loadingMore: false, loadMoreFailed: true)),
      (data) => emit(
        state.copyWith(
          items: [...state.items, ...data.items],
          page: s.page + 1,
          total: data.total,
          hasNext: data.hasNext,
          loadingMore: false,
        ),
      ),
    );
  }

  /// Loads the first page for the current collection and query.
  Future<void> _loadList() async {
    final id = ++_request;
    emit(
      state.copyWith(
        status: ContentStatus.loading,
        items: const [],
        page: 1,
        total: 0,
        hasNext: false,
        loadingMore: false,
        loadMoreFailed: false,
      ),
    );
    final result = await _fetchPage(1);
    if (isClosed || id != _request) return;
    result.fold(
      (f) =>
          emit(state.copyWith(status: ContentStatus.error, error: f.message)),
      (data) => emit(
        state.copyWith(
          items: data.items,
          total: data.total,
          hasNext: data.hasNext,
          status: data.items.isEmpty
              ? ContentStatus.empty
              : ContentStatus.success,
        ),
      ),
    );
  }

  Future<Either<Failure, HadithPageData>> _fetchPage(int page) async {
    final query = state.query;
    final collection = state.collection;
    HadithPageData single(Hadith h) => HadithPageData(items: [h], total: 1);

    if (query.isNotEmpty) {
      if (collection != null && _hadithNumber.hasMatch(query)) {
        return (await _getByNumber(HadithNumberParams(collection, query)))
            .map(single);
      }
      // The server rejects symbol-only text, so don't send it.
      if (!_letterOrDigit.hasMatch(query)) {
        return const Right(HadithPageData(items: []));
      }
      return _search(
        SearchHadithParams(query, collection: collection, page: page),
      );
    }
    if (collection == null) {
      return (await _getRandom(const NoParams())).map(single);
    }
    return _getCollectionPage(HadithCollectionPageParams(collection, page));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
