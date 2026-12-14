import 'dart:async';

import '../../../../core/network/network_info.dart';
import '../../domain/entities/sync_progress.dart';
import '../../domain/repositories/quran_offline_repository.dart';
import '../datasources/quran_cache_datasource.dart';
import '../datasources/quran_remote_datasource.dart';

/// Bulk download of every surah. Each surah is written as soon as it is
/// fetched, so a killed app resumes where it stopped.
class QuranOfflineRepositoryImpl implements QuranOfflineRepository {
  QuranOfflineRepositoryImpl({
    required this.remote,
    required this.cache,
    required this.network,
    this.concurrency = 3,
    this.attempts = 2,
    this.backoff = const Duration(milliseconds: 600),
  });

  final QuranRemoteDataSource remote;
  final QuranCacheDataSource cache;
  final NetworkInfo network;
  final int concurrency;
  final int attempts;
  final Duration backoff;

  static const totalSurahs = 114;
  static const defaultReciterId = '1';

  /// Most-read surahs first, then the rest ascending.
  static const priority = [1, 36, 67, 18, 55, 56, 78];

  static List<int> downloadOrder(Iterable<int> missing) {
    final set = missing.toSet();
    return [
      for (final id in priority)
        if (set.contains(id)) id,
      for (final id in (set.toList()..sort()))
        if (!priority.contains(id)) id,
    ];
  }

  @override
  Future<OfflineLibraryStatus> status() async {
    final cached = await cache.cachedSurahIds();
    return OfflineLibraryStatus(
      done: cached.where((i) => i >= 1 && i <= totalSurahs).length,
      total: totalSurahs,
    );
  }

  @override
  Stream<SyncProgress> syncLibrary() {
    var cancelled = false;
    late final StreamController<SyncProgress> controller;
    controller = StreamController<SyncProgress>(
      onListen: () async {
        try {
          await _run(controller, () => cancelled);
        } catch (e, st) {
          if (!controller.isClosed) controller.addError(e, st);
        } finally {
          if (!controller.isClosed) await controller.close();
        }
      },
      onCancel: () => cancelled = true,
    );
    return controller.stream;
  }

  Future<bool> _online() async {
    try {
      return await network.isConnected;
    } catch (_) {
      return false;
    }
  }

  Future<void> _run(
    StreamController<SyncProgress> out,
    bool Function() cancelled,
  ) async {
    final cached = (await cache.cachedSurahIds())
        .where((i) => i >= 1 && i <= totalSurahs)
        .toSet();
    var done = cached.length;
    out.add(SyncProgress(done: done, total: totalSurahs));
    final queue = downloadOrder([
      for (var i = 1; i <= totalSurahs; i++)
        if (!cached.contains(i)) i,
    ]).toList();
    if (queue.isEmpty) return;

    var stop = false;
    bool halted() => stop || cancelled() || out.isClosed;

    // Surah list is needed for the library screen; best effort.
    if (await cache.surahs() == null && await _online()) {
      try {
        await cache.saveSurahs(await remote.fetchSurahs());
      } catch (_) {}
    }

    Future<void> worker() async {
      while (!halted() && queue.isNotEmpty) {
        final id = queue.removeAt(0);
        if (!await _online()) {
          stop = true;
          return;
        }
        if (await _fetchWithRetry(id, halted)) {
          done++;
          if (!out.isClosed) {
            out.add(
              SyncProgress(done: done, total: totalSurahs, currentSurahId: id),
            );
          }
        }
      }
    }

    await Future.wait([for (var i = 0; i < concurrency; i++) worker()]);
  }

  Future<bool> _fetchWithRetry(int id, bool Function() halted) async {
    for (var attempt = 1; attempt <= attempts; attempt++) {
      if (halted()) return false;
      try {
        final ayats = await remote.fetchSurahAyats(id, defaultReciterId);
        if (ayats.isEmpty) throw StateError('empty surah $id');
        await cache.saveAyats(id, ayats);
        final urls = [for (final a in ayats) a.audioUrl];
        if (urls.every((u) => u.isNotEmpty)) {
          await cache.saveAudioUrls(defaultReciterId, id, urls);
        }
        return true;
      } catch (_) {
        if (attempt < attempts) await Future<void>.delayed(backoff * attempt);
      }
    }
    return false;
  }
}
