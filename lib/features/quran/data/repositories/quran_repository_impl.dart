import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ayat_entity.dart';
import '../../domain/entities/reciter_entity.dart';
import '../../domain/entities/similar_verse_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/entities/tafsir_entity.dart';
import '../../domain/entities/word_entity.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../../../core/network/network_info.dart';
import '../datasources/quran_cache_datasource.dart';
import '../datasources/quran_local_datasource.dart';
import '../datasources/quran_remote_datasource.dart';
import '../models/ayat_model.dart';

/// Offline-first policy (surahs, reciters, ayats):
///  1. cache hit -> return it immediately (no network);
///  2. miss -> remote, written through to the cache;
///  3. remote failure -> bundled content (never a blank screen).
/// The surah list and reciters are refreshed in the background at most once
/// per [staleAfter]; refresh failures are ignored.
/// Ayah text is cached once per surah; the per-reciter audio URL is composed
/// from the `quran_audio_urls` cache (fetched when online and missing, left
/// empty when offline so playback falls back to downloaded files).
class QuranRepositoryImpl implements QuranRepository {
  const QuranRepositoryImpl({
    required this.remote,
    required this.local,
    required this.cache,
    required this.network,
    this.staleAfter = const Duration(hours: 24),
  });

  final QuranRemoteDataSource remote;

  /// Bundled last-resort content.
  final QuranLocalDataSource local;
  final QuranCacheDataSource cache;
  final NetworkInfo network;
  final Duration staleAfter;

  static const _surahsKey = 'surahs';
  static const _recitersKey = 'reciters';

  Future<bool> _online() async {
    try {
      return await network.isConnected;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isStale(String what) async {
    final at = await cache.refreshedAt(what);
    return at == null || DateTime.now().difference(at) >= staleAfter;
  }

  void _refreshInBackground(String what, Future<void> Function() refresh) {
    () async {
      try {
        if (!await _isStale(what) || !await _online()) return;
        await refresh();
        await cache.markRefreshed(what);
      } catch (_) {}
    }();
  }

  @override
  Future<Either<Failure, List<SurahEntity>>> getSurahs() async {
    final cached = await cache.surahs();
    if (cached != null) {
      _refreshInBackground(
        _surahsKey,
        () async => cache.saveSurahs(await remote.fetchSurahs()),
      );
      return Right(cached);
    }
    try {
      final fresh = await remote.fetchSurahs();
      await _quiet(() => cache.saveSurahs(fresh));
      await _quiet(() => cache.markRefreshed(_surahsKey));
      return Right(fresh);
    } catch (_) {
      return Right(local.surahs());
    }
  }

  @override
  Future<Either<Failure, List<AyatEntity>>> getSurahAyats(
    int surahId, {
    String reciterId = '1',
  }) async {
    final text = await cache.ayats(surahId);
    if (text != null) {
      final urls = await _audioUrls(surahId, reciterId);
      return Right(_withAudio(text, urls));
    }
    try {
      final fresh = await remote.fetchSurahAyats(surahId, reciterId);
      await _quiet(() => cache.saveAyats(surahId, fresh));
      final urls = [for (final a in fresh) a.audioUrl];
      if (urls.isNotEmpty && urls.every((u) => u.isNotEmpty)) {
        await _quiet(() => cache.saveAudioUrls(reciterId, surahId, urls));
      }
      return Right(fresh);
    } catch (_) {
      return Right(local.ayatsForSurah(surahId));
    }
  }

  /// Cached URLs for the reciter, else (online only) fetched and cached.
  Future<List<String>?> _audioUrls(int surahId, String reciterId) async {
    final cached = await cache.audioUrls(reciterId, surahId);
    if (cached != null) return cached;
    if (!await _online()) return null;
    try {
      final urls = await remote.fetchAyahAudioUrls(surahId, reciterId);
      if (urls.isEmpty) return null;
      await _quiet(() => cache.saveAudioUrls(reciterId, surahId, urls));
      return urls;
    } catch (_) {
      return null;
    }
  }

  List<AyatEntity> _withAudio(List<AyatModel> text, List<String>? urls) {
    if (urls == null) return text;
    return [
      for (var i = 0; i < text.length; i++)
        i < urls.length ? text[i].withAudioUrl(urls[i]) : text[i],
    ];
  }

  @override
  Future<Either<Failure, List<ReciterEntity>>> getReciters() async {
    final cached = await cache.reciters();
    if (cached != null) {
      _refreshInBackground(
        _recitersKey,
        () async => cache.saveReciters(await remote.fetchReciters()),
      );
      return Right(cached);
    }
    try {
      final fresh = await remote.fetchReciters();
      await _quiet(() => cache.saveReciters(fresh));
      await _quiet(() => cache.markRefreshed(_recitersKey));
      return Right(fresh);
    } catch (_) {
      return Right(local.reciters());
    }
  }

  /// A failing cache write must never fail the read that triggered it.
  Future<void> _quiet(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {}
  }

  @override
  Future<Either<Failure, List<AyatEntity>>> searchAyats(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const Right([]);
    try {
      return Right(await remote.searchAyats(q));
    } catch (_) {
      return Right(local.searchAyats(q));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAyahAudioUrls(
    int surahId,
    String reciterId,
  ) async {
    final cached = await cache.audioUrls(reciterId, surahId);
    if (cached != null) return Right(cached);
    try {
      final urls = await remote.fetchAyahAudioUrls(surahId, reciterId);
      if (urls.isNotEmpty) {
        await _quiet(() => cache.saveAudioUrls(reciterId, surahId, urls));
      }
      return Right(urls);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Right(await body());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, TafsirEntity>> getTafsir(
    String sourceKey,
    int surahId,
    int ayah,
  ) => _guard(() => remote.fetchTafsir(sourceKey, surahId, ayah));

  @override
  Future<Either<Failure, List<WordEntity>>> getWords(int surahId, int ayah) =>
      _guard(() => remote.fetchWords(surahId, ayah));

  @override
  Future<Either<Failure, List<SimilarVerseEntity>>> getSimilarVerses(
    int surahId,
    int ayah,
  ) => _guard(() => remote.fetchSimilarVerses(surahId, ayah));
}
