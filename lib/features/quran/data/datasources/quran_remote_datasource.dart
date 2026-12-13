import 'package:flutter/foundation.dart' show compute;

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/ayat_model.dart';
import '../models/reciter_model.dart';
import '../models/similar_verse_model.dart';
import '../models/surah_model.dart';
import '../models/tafsir_model.dart';
import '../models/word_model.dart';
import 'quran_bundled_data.dart';

abstract interface class QuranRemoteDataSource {
  Future<List<SurahModel>> fetchSurahs();
  Future<List<AyatModel>> fetchSurahAyats(int surahId, String reciterId);
  Future<List<ReciterModel>> fetchReciters();
  Future<List<AyatModel>> searchAyats(String query);
  Future<List<String>> fetchAyahAudioUrls(int surahId, String reciterId);
  Future<TafsirModel> fetchTafsir(String sourceKey, int surahId, int ayah);
  Future<List<WordModel>> fetchWords(int surahId, int ayah);
  Future<List<SimilarVerseModel>> fetchSimilarVerses(int surahId, int ayah);
}

class QuranRemoteDataSourceImpl implements QuranRemoteDataSource {
  QuranRemoteDataSourceImpl(this._api);

  final ApiClient _api;
  final Map<String, List<AyatModel>> _ayatCache = {};

  @override
  Future<List<SurahModel>> fetchSurahs() async {
    final data = await _api.getJson(ApiEndpoints.surahs);
    final list = (data['surahs'] as List).cast<Json>();
    final bundled = {for (final s in QuranBundledData.surahs) s.id: s};
    return list
        .map((j) => SurahModel.fromApi(j, bundled: bundled[j['number'] as int]))
        .toList();
  }

  @override
  Future<List<AyatModel>> fetchSurahAyats(int surahId, String reciterId) async {
    final key = '$surahId:$reciterId';
    final cached = _ayatCache[key];
    if (cached != null) return cached;
    final data = await _api.getJson(
      ApiEndpoints.surah(surahId),
      query: {'reciter': reciterId},
    );
    final raw = data['verses'] as List;
    final ayats = raw.length > 40
        ? await compute(AyatModel.parseVerses, (surahId, raw))
        : AyatModel.parseVerses((surahId, raw));
    return _ayatCache[key] = ayats;
  }

  @override
  Future<List<ReciterModel>> fetchReciters() async {
    final data = await _api.getJson(ApiEndpoints.reciters);
    return (data['reciters'] as List)
        .map((e) => ReciterModel.fromApi(e as Json))
        .toList();
  }

  @override
  Future<List<AyatModel>> searchAyats(String query) async {
    final data = await _api.getJson(
      ApiEndpoints.search,
      query: {'q': query, 'limit': 50, 'translation': 'all'},
    );
    return (data['results'] as List)
        .cast<Json>()
        .map(AyatModel.fromSearchHit)
        .toList();
  }

  @override
  Future<List<String>> fetchAyahAudioUrls(int surahId, String reciterId) async {
    final data = await _api.getJson(
      ApiEndpoints.surahAudio(surahId),
      query: {'reciter': reciterId},
    );
    return (data['ayah_by_ayah'] as List)
        .map((e) => (e as Json)['audio_url'] as String)
        .toList();
  }

  @override
  Future<TafsirModel> fetchTafsir(
    String sourceKey,
    int surahId,
    int ayah,
  ) async {
    final data = await _api.getJson(
      ApiEndpoints.tafsirAyah(sourceKey, surahId, ayah),
    );
    return TafsirModel.fromJson(sourceKey, data);
  }

  @override
  Future<List<WordModel>> fetchWords(int surahId, int ayah) async {
    final data = await _api.getJson(ApiEndpoints.words(surahId, ayah));
    return (data['words'] as List)
        .cast<Json>()
        .where((w) => w['type'] == 'word')
        .map(WordModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<SimilarVerseModel>> fetchSimilarVerses(
    int surahId,
    int ayah,
  ) async {
    final data = await _api.getJson(ApiEndpoints.mutashabihat(surahId, ayah));
    final list =
        (data['similar_verses'] ?? data['similar'] ?? const []) as List;
    return list.map(SimilarVerseModel.fromJson).toList(growable: false);
  }
}
