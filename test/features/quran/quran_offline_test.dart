import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/exceptions.dart';
import 'package:quran_audiobook/core/network/network_info.dart';
import 'package:quran_audiobook/core/storage/document_store.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_cache_datasource.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:quran_audiobook/features/quran/data/models/ayat_model.dart';
import 'package:quran_audiobook/features/quran/data/models/reciter_model.dart';
import 'package:quran_audiobook/features/quran/data/repositories/quran_offline_repository_impl.dart';
import 'package:quran_audiobook/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/offline_library_usecases.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/offline_library_cubit.dart';
import 'package:sembast/sembast_memory.dart';

class _MockRemote extends Mock implements QuranRemoteDataSource {}

class _FakeNet implements NetworkInfo {
  bool online = true;
  final _ctrl = StreamController<bool>.broadcast();

  void set(bool v) {
    online = v;
    _ctrl.add(v);
  }

  @override
  Future<bool> get isConnected async => online;
  @override
  Future<ConnectionKind> get kind async =>
      online ? ConnectionKind.wifi : ConnectionKind.none;
  @override
  Stream<bool> get onConnectionChanged => _ctrl.stream;
}

List<AyatModel> _ayats(int surah, {bool audio = true, int n = 3}) => [
  for (var i = 1; i <= n; i++)
    AyatModel(
      id: surah * 1000 + i,
      surahId: surah,
      ayatNumber: i,
      arabicText: 'ar$i',
      transliteration: 'tr$i',
      englishTranslation: 'en$i',
      banglaTranslation: 'bn$i',
      audioUrl: audio ? 'http://a/$surah/$i.mp3' : '',
    ),
];

void main() {
  late _MockRemote remote;
  late _FakeNet net;
  late DocumentStore store;
  late QuranCacheDataSourceImpl cache;
  late QuranRepositoryImpl repo;
  var dbN = 0;

  setUp(() async {
    remote = _MockRemote();
    net = _FakeNet();
    store = SembastDocumentStore(
      await databaseFactoryMemory.openDatabase('offline_${dbN++}'),
    );
    cache = QuranCacheDataSourceImpl(store);
    repo = QuranRepositoryImpl(
      remote: remote,
      local: const QuranLocalDataSourceImpl(),
      cache: cache,
      network: net,
    );
  });

  group('repository', () {
    test('write-through then cache-first (remote hit once)', () async {
      when(() => remote.fetchSurahAyats(2, '1'))
          .thenAnswer((_) async => _ayats(2));
      final first = (await repo.getSurahAyats(2)).getOrElse(() => []);
      expect(first.first.audioUrl, 'http://a/2/1.mp3');
      net.online = false;
      final second = (await repo.getSurahAyats(2)).getOrElse(() => []);
      expect(second, hasLength(3));
      expect(second.first.audioUrl, 'http://a/2/1.mp3');
      verify(() => remote.fetchSurahAyats(2, '1')).called(1);
    });

    test(
      'audio url composition per reciter; offline leaves it empty',
      () async {
        await cache.saveAyats(2, _ayats(2, audio: false));
        await cache.saveAudioUrls('1', 2, ['x1', 'x2', 'x3']);
        net.online = false;
        var r = (await repo.getSurahAyats(
          2,
          reciterId: '1',
        )).getOrElse(() => []);
        expect(r.map((a) => a.audioUrl), ['x1', 'x2', 'x3']);
        r = (await repo.getSurahAyats(2, reciterId: '7')).getOrElse(() => []);
        expect(r.every((a) => a.audioUrl.isEmpty), isTrue);
        expect(r.first.arabicText, 'ar1');

        net.online = true;
        when(() => remote.fetchAyahAudioUrls(2, '7'))
            .thenAnswer((_) async => ['y1', 'y2', 'y3']);
        r = (await repo.getSurahAyats(2, reciterId: '7')).getOrElse(() => []);
        expect(r.last.audioUrl, 'y3');
        expect(await cache.audioUrls('7', 2), ['y1', 'y2', 'y3']);
        verifyNever(() => remote.fetchSurahAyats(any(), any()));
      },
    );

    test('offline with empty cache falls back to bundled', () async {
      when(() => remote.fetchSurahAyats(any(), any()))
          .thenThrow(const NetworkException());
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      when(() => remote.fetchReciters()).thenThrow(const NetworkException());
      expect((await repo.getSurahs()).getOrElse(() => []), hasLength(114));
      expect((await repo.getReciters()).getOrElse(() => []), isNotEmpty);
      expect((await repo.getSurahAyats(1)).getOrElse(() => []), isNotEmpty);
    });

    test(
      'surah list: cached after first fetch, stale refresh at most daily',
      () async {
        var calls = 0;
        when(() => remote.fetchSurahs()).thenAnswer((_) async {
          calls++;
          return const QuranLocalDataSourceImpl().surahs();
        });
        await repo.getSurahs();
        await repo.getSurahs();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(calls, 1);
        // Force staleness.
        await store.write('quran_meta', 'surahs', 0);
        await repo.getSurahs();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(calls, 2);
      },
    );

    test('reciters cached', () async {
      when(() => remote.fetchReciters()).thenAnswer(
        (_) async => [
          const ReciterModel(id: '9', name: 'N', style: 'S', description: 'D'),
        ],
      );
      await repo.getReciters();
      net.online = false;
      when(() => remote.fetchReciters()).thenThrow(const NetworkException());
      final r = (await repo.getReciters()).getOrElse(() => []);
      expect(r.single.id, '9');
    });

    test('corrupted cache entry is a miss', () async {
      await store.write('quran_ayats', '2', 'garbage');
      when(() => remote.fetchSurahAyats(2, '1'))
          .thenAnswer((_) async => _ayats(2));
      final r = (await repo.getSurahAyats(2)).getOrElse(() => []);
      expect(r, hasLength(3));
      expect(await cache.ayats(2), hasLength(3));
      await store.write('quran_ayats', '3', [
        {'bad': 1},
      ]);
      expect(await cache.ayats(3), isNull);
    });
  });

  group('sync', () {
    QuranOfflineRepositoryImpl make({int concurrency = 3}) =>
        QuranOfflineRepositoryImpl(
          remote: remote,
          cache: cache,
          network: net,
          concurrency: concurrency,
          backoff: Duration.zero,
        );

    test('download order', () {
      expect(QuranOfflineRepositoryImpl.downloadOrder([2, 1, 78, 36, 3]), [
        1,
        36,
        78,
        2,
        3,
      ]);
    });

    test('skips cached surahs, writes each, respects concurrency', () async {
      await cache.saveAyats(1, _ayats(1));
      var running = 0;
      var peak = 0;
      final fetched = <int>[];
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      when(() => remote.fetchSurahAyats(any(), any())).thenAnswer((i) async {
        final id = i.positionalArguments[0] as int;
        running++;
        if (running > peak) peak = running;
        await Future<void>.delayed(const Duration(milliseconds: 1));
        running--;
        fetched.add(id);
        return _ayats(id);
      });
      final events = await make().syncLibrary().toList();
      expect(fetched, isNot(contains(1)));
      expect(fetched.length, 113);
      expect(peak, lessThanOrEqualTo(3));
      expect(events.first.done, 1);
      expect(events.last.done, 114);
      expect((await make().status()).isComplete, isTrue);
      expect(await cache.audioUrls('1', 36), isNotNull);
    });

    test('stops when offline and resumes later without refetching', () async {
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      var count = 0;
      var armed = true;
      when(() => remote.fetchSurahAyats(any(), any())).thenAnswer((i) async {
        count++;
        if (armed && count == 10) net.online = false;
        return _ayats(i.positionalArguments[0] as int);
      });
      await make(concurrency: 1).syncLibrary().drain<void>();
      final st = await make().status();
      expect(st.done, 10);
      net.online = true;
      armed = false;
      count = 0;
      await make().syncLibrary().drain<void>();
      expect(count, 104);
      expect((await make().status()).isComplete, isTrue);
    });

    test('retries a failing surah', () async {
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      final tries = <int, int>{};
      when(() => remote.fetchSurahAyats(any(), any())).thenAnswer((i) async {
        final id = i.positionalArguments[0] as int;
        tries[id] = (tries[id] ?? 0) + 1;
        if (id == 5 && tries[id] == 1) throw const NetworkException();
        return _ayats(id);
      });
      await make().syncLibrary().drain<void>();
      expect(tries[5], 2);
      expect((await make().status()).isComplete, isTrue);
    });

    test('cancelling the subscription stops fetching', () async {
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      var count = 0;
      when(() => remote.fetchSurahAyats(any(), any())).thenAnswer((i) async {
        count++;
        await Future<void>.delayed(const Duration(milliseconds: 1));
        return _ayats(i.positionalArguments[0] as int);
      });
      final sub = make().syncLibrary().listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await sub.cancel();
      final at = count;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(count, lessThanOrEqualTo(at + 3));
      expect(count, lessThan(114));
    });
  });

  group('cubit', () {
    test('pauses offline, auto-resumes when online, completes', () async {
      when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
      when(() => remote.fetchSurahAyats(any(), any()))
          .thenAnswer((i) async => _ayats(i.positionalArguments[0] as int));
      final offline = QuranOfflineRepositoryImpl(
        remote: remote,
        cache: cache,
        network: net,
        backoff: Duration.zero,
      );
      final cubit = OfflineLibraryCubit(
        sync: SyncQuranLibrary(offline),
        getStatus: GetOfflineLibraryStatus(offline),
        network: net,
      );
      net.online = false;
      await cubit.start();
      expect(cubit.state.status, OfflineLibraryStatusKind.pausedOffline);
      expect(cubit.state.total, 114);
      await cubit.start(); // idempotent
      final done = cubit.stream.firstWhere((s) => s.isComplete);
      net.set(true);
      final s = await done.timeout(const Duration(seconds: 10));
      expect(s.done, 114);
      await cubit.close();
    });
  });
}
