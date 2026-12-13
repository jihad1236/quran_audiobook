import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/network/dio_client.dart';
import 'package:quran_audiobook/features/downloads/data/datasources/downloads_file_datasource.dart';
import 'package:quran_audiobook/features/downloads/data/datasources/downloads_file_datasource_web.dart';
import 'package:quran_audiobook/features/downloads/data/repositories/downloads_repository_impl.dart';
import 'package:quran_audiobook/features/downloads/domain/entities/download_item_entity.dart';
import 'package:quran_audiobook/features/downloads/domain/repositories/downloads_repository.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_ayah_audio_urls.dart';

class _MockDio extends Mock implements DioClient {}

class _MockGetUrls extends Mock implements GetAyahAudioUrls {}

/// In-memory stand-in for the file system.
class _FakeFiles implements DownloadsFileDataSource {
  final Set<String> ayahs = {};
  final Set<String> done = {};
  final Set<String> parts = {};

  @override
  bool get isSupported => true;

  @override
  Future<String?> localAyahPath(String r, int s, int a) async =>
      ayahs.contains('$r/$s/$a') ? '/fake/$r/$s/$a.mp3' : null;

  @override
  Future<bool> hasAyah(String r, int s, int a) async =>
      ayahs.contains('$r/$s/$a');

  @override
  Future<String> partPath(String r, int s, int a) async {
    parts.add('$r/$s/$a');
    return '/fake/$r/$s/$a.mp3.part';
  }

  @override
  Future<void> commitAyah(String r, int s, int a) async {
    parts.remove('$r/$s/$a');
    ayahs.add('$r/$s/$a');
  }

  @override
  Future<void> markDone(String r, int s) async => done.add('$r/$s');

  @override
  Future<int> surahBytes(String r, int s) async =>
      ayahs.where((e) => e.startsWith('$r/$s/')).length * 1024 * 1024;

  @override
  Future<List<(String, int)>> completed() async => [
    for (final d in done) (d.split('/')[0], int.parse(d.split('/')[1])),
  ];

  @override
  Future<void> deleteSurah(String r, int s) async {
    ayahs.removeWhere((e) => e.startsWith('$r/$s/'));
    done.remove('$r/$s');
  }
}

void main() {
  late _FakeFiles files;
  late _MockDio dio;
  late _MockGetUrls getUrls;
  late DownloadsRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(const GetAyahAudioUrlsParams(1, 'r')));

  setUp(() {
    files = _FakeFiles();
    dio = _MockDio();
    getUrls = _MockGetUrls();
    repo = DownloadsRepositoryImpl(
      files: files,
      dio: dio,
      getAyahAudioUrls: getUrls,
    );
    when(
      () => dio.downloadFile(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async {});
  });

  test('localAyahPath returns null when missing, path when present', () async {
    expect(
      await repo.localAyahPath('r', 1, 1),
      const Right<Failure, String?>(null),
    );
    files.ayahs.add('r/1/1');
    expect(
      await repo.localAyahPath('r', 1, 1),
      const Right<Failure, String?>('/fake/r/1/1.mp3'),
    );
  });

  test(
    'downloadSurah saves missing ayahs, skips existing, completes',
    () async {
      files.ayahs.add('r/1/1');
      when(() => getUrls(any()))
          .thenAnswer((_) async => const Right(['u1', 'u2', 'u3']));
      final events = await repo.downloadSurah('r', 1).toList();
      final values = events
          .map((e) => e.getOrElse(() => throw 'fail'))
          .toList();
      expect(values.map((e) => e.progress), [1 / 3, 2 / 3, 1.0, 1.0]);
      expect(values.last.isDone, isTrue);
      expect(files.done, {'r/1'});
      expect(files.ayahs.length, 3);
      verify(
        () => dio.downloadFile(
          any(),
          any(),
          onReceiveProgress: any(named: 'onReceiveProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(2); // ayah 1 already on disk
    },
  );

  test('downloadSurah emits a failure when urls cannot be fetched', () async {
    when(() => getUrls(any()))
        .thenAnswer((_) async => const Left(NetworkFailure('offline')));
    final events = await repo.downloadSurah('r', 1).toList();
    expect(events, [const Left<Failure, dynamic>(NetworkFailure('offline'))]);
  });

  test('transfer errors become a retryable failure', () async {
    when(() => getUrls(any())).thenAnswer((_) async => const Right(['u1']));
    when(
      () => dio.downloadFile(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenThrow(DioException(requestOptions: RequestOptions()));
    final events = await repo.downloadSurah('r', 1).toList();
    expect(events.single.isLeft(), isTrue);
    expect(files.done, isEmpty);
  });

  test('getCompletedDownloads lists done surahs with size', () async {
    files.ayahs.addAll(['r/2/1', 'r/2/2']);
    files.done.add('r/2');
    final items = (await repo.getCompletedDownloads()).getOrElse(() => []);
    expect(items.single.id, 'r:2');
    expect(items.single.totalMb, 2.0);
    expect(items.single.status, DownloadStatus.completed);
  });

  test('deleteDownload removes files', () async {
    files.ayahs.add('r/2/1');
    files.done.add('r/2');
    expect(await repo.deleteDownload('r', 2), const Right<Failure, Unit>(unit));
    expect(files.ayahs, isEmpty);
    expect(files.done, isEmpty);
  });

  group('web (no file system)', () {
    late DownloadsRepositoryImpl web;
    setUp(() {
      web = DownloadsRepositoryImpl(
        files: const UnsupportedDownloadsFileDataSource(),
        dio: dio,
        getAyahAudioUrls: getUrls,
      );
    });

    test('localAyahPath is Right(null), listing is empty', () async {
      expect(
        await web.localAyahPath('r', 1, 1),
        const Right<Failure, String?>(null),
      );
      expect(
        (await web.getCompletedDownloads()).fold((_) => null, (l) => l),
        isEmpty,
      );
    });

    test('starting a download yields UnsupportedFailure', () async {
      final events = await web.downloadSurah('r', 1).toList();
      expect(events, [
        const Left<Failure, dynamic>(
          UnsupportedFailure(downloadsUnsupportedMessage),
        ),
      ]);
    });
  });
}
