import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/hadith_entity.dart';
import '../models/asma_name_model.dart';
import '../models/dua_model.dart';
import '../models/hadith_model.dart';

abstract interface class IslamicContentRemoteDataSource {
  Future<List<HadithCollectionModel>> fetchHadithCollections();
  Future<HadithModel> fetchRandomHadith();
  Future<HadithPageData> searchHadith(
    String query, {
    String? collection,
    int page = 1,
  });
  Future<HadithPageData> fetchHadithCollectionPage(String collection, int page);
  Future<HadithModel> fetchHadithByNumber(String collection, String number);

  Future<List<DuaCategoryModel>> fetchDuaCategories();
  Future<DuaModel> fetchRandomDua();
  Future<List<DuaModel>> searchDuas(String query);
  Future<List<DuaModel>> fetchCategoryDuas(String categoryId);

  Future<List<AsmaNameModel>> fetchAsmaNames();
  Future<List<AsmaNameModel>> searchAsmaNames(String query);
  Future<List<AsmaNameModel>> fetchDailyAsmaNames(int day);
}

class IslamicContentRemoteDataSourceImpl
    implements IslamicContentRemoteDataSource {
  const IslamicContentRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  List<Json> _list(Object? raw) =>
      (raw as List).map((e) => Json.from(e as Map)).toList();

  @override
  Future<List<HadithCollectionModel>> fetchHadithCollections() async {
    final d = await _api.getJson(ApiEndpoints.hadithCollections);
    return _list(d['collections']).map(HadithCollectionModel.fromJson).toList();
  }

  @override
  Future<HadithModel> fetchRandomHadith() async => HadithModel.fromJson(
    await _api.getJson(ApiEndpoints.hadithRandom, cache: false),
  );

  @override
  Future<HadithPageData> searchHadith(
    String query, {
    String? collection,
    int page = 1,
  }) => _hadithPage(ApiEndpoints.hadithSearch, {
    'q': query,
    'page': page,
    'limit': 20,
    'collection': ?collection,
  });

  @override
  Future<HadithPageData> fetchHadithCollectionPage(
    String collection,
    int page,
  ) => _hadithPage(ApiEndpoints.hadithCollection(collection), {
    'page': page,
    'limit': 15,
  });

  @override
  Future<HadithModel> fetchHadithByNumber(
    String collection,
    String number,
  ) async => HadithModel.fromJson(
    await _api.getJson(ApiEndpoints.hadithByNumber(collection, number)),
  );

  Future<HadithPageData> _hadithPage(
    String path,
    Map<String, dynamic> query,
  ) async {
    final d = await _api.getJson(path, query: query);
    final pagination = d['pagination'] as Map;
    return HadithPageData(
      // Hadith bodies can be large: decode off the UI thread.
      items: await compute(HadithModel.parseList, d['hadiths'] as List),
      total: (pagination['total'] as num).toInt(),
      hasNext: pagination['hasNext'] == true,
    );
  }

  @override
  Future<List<DuaCategoryModel>> fetchDuaCategories() async {
    final d = await _api.getJson(ApiEndpoints.duaCategories);
    return _list(d['categories']).map(DuaCategoryModel.fromJson).toList();
  }

  @override
  Future<DuaModel> fetchRandomDua() async => DuaModel.fromJson(
    await _api.getJson(ApiEndpoints.duaRandom, cache: false),
  );

  @override
  Future<List<DuaModel>> searchDuas(String query) async {
    final d = await _api.getJson(ApiEndpoints.duaSearch, query: {'q': query});
    return _list(d['results']).map(DuaModel.fromJson).toList();
  }

  @override
  Future<List<DuaModel>> fetchCategoryDuas(String categoryId) async {
    final d = await _api.getJson(ApiEndpoints.duaCategory(categoryId));
    return _list(d['duas']).map(DuaModel.fromJson).toList();
  }

  @override
  Future<List<AsmaNameModel>> fetchAsmaNames() async {
    final d = await _api.getJson(ApiEndpoints.asma);
    return _list(d['names']).map(AsmaNameModel.fromJson).toList();
  }

  @override
  Future<List<AsmaNameModel>> searchAsmaNames(String query) async {
    final d = await _api.getJson(ApiEndpoints.asmaSearch, query: {'q': query});
    return _list(d['results'] ?? d['names'])
        .map(AsmaNameModel.fromJson)
        .toList();
  }

  @override
  Future<List<AsmaNameModel>> fetchDailyAsmaNames(int day) async {
    final d = await _api.getJson(ApiEndpoints.asmaDaily(day));
    return _list(d['names']).map(AsmaNameModel.fromJson).toList();
  }
}
