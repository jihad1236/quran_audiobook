import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/exceptions.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/network/network_info.dart';
import 'package:quran_audiobook/core/storage/document_store.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_cache_datasource.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:quran_audiobook/features/quran/data/models/similar_verse_model.dart';
import 'package:quran_audiobook/features/quran/data/models/tafsir_model.dart';
import 'package:quran_audiobook/features/quran/data/repositories/quran_repository_impl.dart';

class _FakeNet implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
  @override
  Future<ConnectionKind> get kind async => ConnectionKind.wifi;
  @override
  Stream<bool> get onConnectionChanged => const Stream.empty();
}

class _MockRemote extends Mock implements QuranRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late QuranRepositoryImpl repo;

  setUp(() async {
    final store = SembastDocumentStore(
      await databaseFactoryMemory.openDatabase('repo_basic'),
    );
    final net = _FakeNet();
    remote = _MockRemote();
    repo = QuranRepositoryImpl(
      remote: remote,
      local: const QuranLocalDataSourceImpl(),
      cache: QuranCacheDataSourceImpl(store),
      network: net,
    );
  });

  test('getTafsir returns the entity', () async {
    when(() => remote.fetchTafsir('ibn_kathir', 1, 1)).thenAnswer(
      (_) async => const TafsirModel(sourceKey: 'ibn_kathir', text: 'x'),
    );
    final r = await repo.getTafsir('ibn_kathir', 1, 1);
    expect(r.getOrElse(() => throw 'fail').text, 'x');
  });

  test('getTafsir maps server exceptions to ServerFailure', () async {
    when(() => remote.fetchTafsir(any(), any(), any()))
        .thenThrow(const ServerException('boom'));
    final r = await repo.getTafsir('maarif', 2, 3);
    expect(r, const Left<Failure, dynamic>(ServerFailure('boom')));
  });

  test('getTafsir maps network exceptions to NetworkFailure', () async {
    when(() => remote.fetchTafsir(any(), any(), any()))
        .thenThrow(const NetworkException());
    final r = await repo.getTafsir('maarif', 1, 1);
    expect(r.isLeft(), isTrue);
    r.fold((f) => expect(f, isA<NetworkFailure>()), (_) {});
  });

  test('getSurahs falls back to bundled data when offline', () async {
    when(() => remote.fetchSurahs()).thenThrow(const NetworkException());
    final r = await repo.getSurahs();
    expect(r.getOrElse(() => []), hasLength(114));
  });

  group('models', () {
    test('tafsir text is trimmed, missing text is empty', () {
      expect(
        TafsirModel.fromJson('k', {
          'tafsir': {'text': '  hi \n'},
        }).text,
        'hi',
      );
      expect(TafsirModel.fromJson('k', {}).isEmpty, isTrue);
    });

    test('similar verse accepts maps and plain strings', () {
      final m = SimilarVerseModel.fromJson({
        'verse_key': '2:1',
        'arabic': 'a',
        'english': 'e',
      });
      expect((m.verseKey, m.arabic, m.translation), ('2:1', 'a', 'e'));
      expect(SimilarVerseModel.fromJson('plain').translation, 'plain');
    });
  });
}
