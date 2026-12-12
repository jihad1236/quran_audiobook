import 'dart:async';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../datasources/quran_dummy_data.dart';
import '../models/ayat_model.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';

typedef Json = Map<String, dynamic>;

/// All UmmahAPI access. Quran data falls back to bundled data when offline;
/// the "Islamic tools" calls surface errors to the UI instead.
class QuranRepository {
  QuranRepository({required DioClient dioClient}) : _dioClient = dioClient;

  final DioClient _dioClient;
  final Map<String, List<AyatModel>> _ayatCache = {};
  final Map<String, dynamic> _jsonCache = {};

  // ---------------------------------------------------------------- core
  /// GET + unwrap `data`. Cached by path+query for the session.
  Future<dynamic> _data(
    String path, {
    Map<String, dynamic>? query,
    bool cache = true,
  }) async {
    final key = '$path?${query ?? ''}';
    if (cache && _jsonCache.containsKey(key)) return _jsonCache[key];
    final res = await _dioClient.get<dynamic>(path, queryParameters: query);
    final body = res.data;
    if (body is! Map || body['success'] != true) {
      throw ApiException(
        body is Map ? '${body['message'] ?? 'Request failed'}' : 'Bad response',
      );
    }
    final data = body['data'];
    if (cache) _jsonCache[key] = data;
    return data;
  }

  Future<Json> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool cache = true,
  }) async => Map<String, dynamic>.from(
    await _data(path, query: query, cache: cache) as Map,
  );

  Future<Json> postJson(String path, Json body) async {
    final res = await _dioClient.post<dynamic>(path, data: body);
    final b = res.data;
    if (b is! Map || b['success'] != true) {
      throw ApiException(
        b is Map ? '${b['message'] ?? 'Failed'}' : 'Bad response',
      );
    }
    return Map<String, dynamic>.from(b['data'] as Map);
  }

  // --------------------------------------------------------------- quran
  Future<List<SurahModel>> fetchSurahs() async {
    try {
      final data = await getJson(ApiEndpoints.surahs);
      final list = (data['surahs'] as List).cast<Json>();
      final local = {for (final s in QuranDummyData.surahs) s.id: s};
      return list.map((j) {
        final id = j['number'] as int;
        final base = local[id];
        return SurahModel(
          id: id,
          nameArabic: j['name_arabic'] as String,
          nameEnglish: j['name_english'] as String,
          nameBangla: base?.nameBangla ?? j['name_english'] as String,
          revelationType: j['revelation_place'] == 'madinah'
              ? RevelationType.madani
              : RevelationType.makki,
          totalAyat: j['verses_count'] as int,
          description: (j['name_translation'] as String?) ?? '',
          isFeatured: base?.isFeatured ?? false,
        );
      }).toList();
    } catch (_) {
      return QuranDummyData.surahs;
    }
  }

  AyatModel _ayatFromVerse(int surahId, Json v, {String? audio}) {
    final tr = (v['translations'] as Map?)?.cast<String, dynamic>() ?? {};
    final a = v['audio'];
    final url = audio ?? (a is Map ? (a['ayah_audio'] as String?) ?? '' : '');
    final n = v['ayah'] as int;
    return AyatModel(
      id: surahId * 1000 + n,
      surahId: surahId,
      ayatNumber: n,
      arabicText: v['arabic'] as String,
      transliteration: (v['transliteration'] as String?) ?? '',
      englishTranslation:
          (tr['sahih_international'] ?? v['translation'] ?? '') as String,
      banglaTranslation: (tr['bengali'] ?? '') as String,
      audioUrl: url,
    );
  }

  /// Ayat list for a Surah (text, translations, per-ayah audio URL).
  Future<List<AyatModel>> fetchSurahAyats(
    int surahId, {
    String reciterId = '1',
  }) async {
    final key = '$surahId:$reciterId';
    final cached = _ayatCache[key];
    if (cached != null) return cached;
    try {
      final data = await getJson(
        ApiEndpoints.surah(surahId),
        query: {'reciter': reciterId},
      );
      final verses = (data['verses'] as List).cast<Json>();
      final ayats = verses.map((v) => _ayatFromVerse(surahId, v)).toList();
      _ayatCache[key] = ayats;
      return ayats;
    } catch (_) {
      return QuranDummyData.ayatsForSurah(surahId);
    }
  }

  Future<List<ReciterModel>> fetchReciters() async {
    try {
      final data = await getJson(ApiEndpoints.reciters);
      return (data['reciters'] as List)
          .map((e) => ReciterModel.fromApi(e as Json))
          .toList();
    } catch (_) {
      return QuranDummyData.reciters;
    }
  }

  /// Ayah-by-ayah audio URLs for a Surah + reciter (used for downloads).
  Future<List<String>> fetchAyahAudioUrls(int surahId, String reciterId) async {
    final data = await getJson(
      ApiEndpoints.surahAudio(surahId),
      query: {'reciter': reciterId},
    );
    return (data['ayah_by_ayah'] as List)
        .map((e) => (e as Json)['audio_url'] as String)
        .toList();
  }

  Future<List<AyatModel>> searchAyats(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    try {
      final data = await getJson(
        ApiEndpoints.search,
        query: {'q': q, 'limit': 50, 'translation': 'all'},
      );
      return (data['results'] as List).cast<Json>().map((r) {
        final s = r['surah_number'] as int;
        final n = r['ayah'] as int;
        return AyatModel(
          id: s * 1000 + n,
          surahId: s,
          ayatNumber: n,
          arabicText: r['arabic'] as String,
          transliteration: (r['transliteration'] as String?) ?? '',
          englishTranslation: (r['translation'] as String?) ?? '',
          banglaTranslation: '',
        );
      }).toList();
    } catch (_) {
      return _searchLocal(q);
    }
  }

  List<AyatModel> _searchLocal(String query) {
    final normalized = query.toLowerCase();
    final results = <AyatModel>[];
    for (final surah in QuranDummyData.surahs) {
      for (final ayat in QuranDummyData.ayatsForSurah(surah.id)) {
        final match =
            ayat.arabicText.contains(query) ||
            ayat.englishTranslation.toLowerCase().contains(normalized) ||
            ayat.banglaTranslation.toLowerCase().contains(normalized) ||
            ayat.transliteration.toLowerCase().contains(normalized) ||
            surah.nameEnglish.toLowerCase().contains(normalized) ||
            '${surah.id}:${ayat.ayatNumber}' == normalized;
        if (match) results.add(ayat);
      }
    }
    return results;
  }

  /// Tafsir text for one Ayat (`ibn_kathir`, `maarif`, `muyassar`, `ibn_kathir_ar`).
  Future<String> fetchTafsir(String key, int surah, int ayah) async {
    final data = await getJson(ApiEndpoints.tafsirAyah(key, surah, ayah));
    return ((data['tafsir'] as Map)['text'] as String).trim();
  }

  Future<List<Json>> fetchWords(int surah, int ayah) async {
    final data = await getJson(ApiEndpoints.words(surah, ayah));
    return (data['words'] as List).cast<Json>();
  }

  Future<Json> fetchRandomAyah() =>
      getJson(ApiEndpoints.randomAyah, cache: false);

  Future<Json> fetchJuz(int n) => getJson(ApiEndpoints.juz(n));
}
