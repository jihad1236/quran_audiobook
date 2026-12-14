import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/document_store.dart';
import '../models/ayat_model.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';

/// Persistent cache of Quran content over [DocumentStore].
///
/// Collections: `quran_surahs` (key `all`), `quran_ayats` (key surahId, text
/// only - reciter independent), `quran_reciters` (key `all`),
/// `quran_audio_urls` (key `reciterId:surahId`, list of URLs by ayah order),
/// `quran_meta` (refresh timestamps). Corrupted entries read as a miss.
abstract interface class QuranCacheDataSource {
  Future<List<SurahModel>?> surahs();
  Future<void> saveSurahs(List<SurahModel> items);

  Future<List<ReciterModel>?> reciters();
  Future<void> saveReciters(List<ReciterModel> items);

  Future<List<AyatModel>?> ayats(int surahId);
  Future<void> saveAyats(int surahId, List<AyatModel> items);
  Future<bool> hasAyats(int surahId);

  /// Surah ids that have cached text.
  Future<Set<int>> cachedSurahIds();

  Future<List<String>?> audioUrls(String reciterId, int surahId);
  Future<void> saveAudioUrls(String reciterId, int surahId, List<String> urls);

  Future<DateTime?> refreshedAt(String what);
  Future<void> markRefreshed(String what);
}

class QuranCacheDataSourceImpl implements QuranCacheDataSource {
  QuranCacheDataSourceImpl(this._store, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final DocumentStore _store;
  final DateTime Function() _now;

  static const _all = 'all';

  Future<List<T>?> _readList<T>(
    String collection,
    String key,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final raw = await _store.read(collection, key);
      if (raw is! List || raw.isEmpty) return null;
      return raw
          .map((e) => parse(Map<String, dynamic>.from(e as Map)))
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<SurahModel>?> surahs() =>
      _readList(StorageKeys.quranCacheSurahs, _all, SurahModel.fromJson);

  @override
  Future<void> saveSurahs(List<SurahModel> items) => _store.write(
    StorageKeys.quranCacheSurahs,
    _all,
    items.map((e) => e.toJson()).toList(),
  );

  @override
  Future<List<ReciterModel>?> reciters() =>
      _readList(StorageKeys.quranCacheReciters, _all, ReciterModel.fromJson);

  @override
  Future<void> saveReciters(List<ReciterModel> items) => _store.write(
    StorageKeys.quranCacheReciters,
    _all,
    items.map((e) => e.toJson()).toList(),
  );

  @override
  Future<List<AyatModel>?> ayats(int surahId) =>
      _readList(StorageKeys.quranCacheAyats, '$surahId', AyatModel.fromJson);

  @override
  Future<void> saveAyats(int surahId, List<AyatModel> items) => _store.write(
    StorageKeys.quranCacheAyats,
    '$surahId',
    items.map((e) => e.toJson()).toList(),
  );

  @override
  Future<bool> hasAyats(int surahId) =>
      _store.contains(StorageKeys.quranCacheAyats, '$surahId');

  @override
  Future<Set<int>> cachedSurahIds() async =>
      (await _store.keys(StorageKeys.quranCacheAyats))
          .map(int.tryParse)
          .whereType<int>()
          .toSet();

  @override
  Future<List<String>?> audioUrls(String reciterId, int surahId) async {
    try {
      final raw = await _store.read(
        StorageKeys.quranCacheAudioUrls,
        '$reciterId:$surahId',
      );
      if (raw is! List || raw.isEmpty) return null;
      return raw.cast<String>().toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveAudioUrls(
    String reciterId,
    int surahId,
    List<String> urls,
  ) => _store.write(
    StorageKeys.quranCacheAudioUrls,
    '$reciterId:$surahId',
    urls,
  );

  @override
  Future<DateTime?> refreshedAt(String what) async {
    try {
      final raw = await _store.read(StorageKeys.quranCacheMeta, what);
      return raw is int ? DateTime.fromMillisecondsSinceEpoch(raw) : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> markRefreshed(String what) => _store.write(
    StorageKeys.quranCacheMeta,
    what,
    _now().millisecondsSinceEpoch,
  );
}
