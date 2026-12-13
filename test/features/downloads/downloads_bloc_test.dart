import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/downloads/domain/entities/download_progress_entity.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/cancel_surah_download.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/delete_download.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/download_surah.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/get_completed_downloads.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/surah_download_params.dart';
import 'package:quran_audiobook/features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import 'package:quran_audiobook/features/quran/domain/entities/reciter_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';

class _MockGetCompleted extends Mock implements GetCompletedDownloads {}

class _MockDownloadSurah extends Mock implements DownloadSurah {}

class _MockCancel extends Mock implements CancelSurahDownload {}

class _MockDelete extends Mock implements DeleteDownload {}

const _surah = SurahEntity(
  id: 1,
  nameArabic: 'الفاتحة',
  nameEnglish: 'Al-Fatihah',
  nameBangla: 'ফাতিহা',
  revelationType: RevelationType.makki,
  totalAyat: 7,
);
const _reciter = ReciterEntity(
  id: 'r1',
  name: 'Reciter One',
  style: 'Murattal',
  description: '',
);
const _params = SurahDownloadParams(reciterId: 'r1', surahId: 1);

void main() {
  late _MockGetCompleted getCompleted;
  late _MockDownloadSurah download;
  late _MockCancel cancel;
  late _MockDelete delete;
  late StreamController<Either<Failure, DownloadProgressEntity>> controller;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(_params);
  });

  setUp(() {
    getCompleted = _MockGetCompleted();
    download = _MockDownloadSurah();
    cancel = _MockCancel();
    delete = _MockDelete();
    controller = StreamController();
    when(() => getCompleted(any())).thenAnswer((_) async => const Right([]));
    when(() => download(any())).thenAnswer((_) => controller.stream);
    when(() => cancel(any())).thenAnswer((_) async => const Right(unit));
    when(() => delete(any())).thenAnswer((_) async => const Right(unit));
  });

  tearDown(() {
    controller.close();
  });

  DownloadsBloc build() => DownloadsBloc(
    getCompletedDownloads: getCompleted,
    downloadSurah: download,
    cancelSurahDownload: cancel,
    deleteDownload: delete,
  );

  const downloading = DownloadItemEntity(
    id: 'r1:1',
    surahId: 1,
    surahName: 'Al-Fatihah',
    reciterId: 'r1',
    reciterName: 'Reciter One',
    totalMb: 0,
    status: DownloadStatus.downloading,
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'loads completed downloads from disk',
    build: () {
      when(() => getCompleted(any())).thenAnswer(
        (_) async => const Right([
          DownloadItemEntity(
            id: 'r1:2',
            surahId: 2,
            surahName: 'Surah 2',
            reciterName: 'Reciter r1',
            reciterId: 'r1',
            totalMb: 3.2,
            progress: 1,
            status: DownloadStatus.completed,
          ),
        ]),
      );
      return build();
    },
    verify: (b) {
      expect(b.state.downloadedSurahIds, {2});
      expect(b.state.totalDownloadedMb, 3.2);
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'start -> progress -> completed',
    build: build,
    act: (b) async {
      b.add(const StartDownloadEvent(_surah, _reciter));
      await Future<void>.delayed(Duration.zero);
      controller.add(const Right(DownloadProgressEntity(0.5)));
      await Future<void>.delayed(Duration.zero);
      controller.add(
        const Right(DownloadProgressEntity(1, totalBytes: 2 * 1024 * 1024)),
      );
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      final item = b.state.byId('r1:1')!;
      expect(item.status, DownloadStatus.completed);
      expect(item.progress, 1);
      expect(item.totalMb, 2.0);
      expect(b.state.downloadedSurahIds, {1});
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'throttles progress ticks',
    build: build,
    act: (b) async {
      b.add(const StartDownloadEvent(_surah, _reciter));
      await Future<void>.delayed(Duration.zero);
      for (var i = 1; i <= 10; i++) {
        controller.add(Right(DownloadProgressEntity(i / 1000)));
      }
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      // 0.1% steps inside 200 ms: only the first tick gets through.
      expect(b.state.byId('r1:1')!.progress, 0.001);
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'failure pauses the item and reports the error',
    build: build,
    act: (b) async {
      b.add(const StartDownloadEvent(_surah, _reciter));
      await Future<void>.delayed(Duration.zero);
      controller.add(const Left(ServerFailure('boom')));
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      expect(b.state.byId('r1:1')!.status, DownloadStatus.paused);
      expect(b.state.error, 'boom');
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'unsupported platform removes the item and reports it',
    build: build,
    act: (b) async {
      b.add(const StartDownloadEvent(_surah, _reciter));
      await Future<void>.delayed(Duration.zero);
      controller.add(const Left(UnsupportedFailure('no files')));
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      expect(b.state.items, isEmpty);
      expect(b.state.error, 'no files');
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'pause cancels the transfer, resume restarts it',
    build: build,
    seed: () => const DownloadsState(items: [downloading]),
    act: (b) async {
      b.add(const PauseDownloadEvent('r1:1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      b.add(const ResumeDownloadEvent('r1:1'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      // pause + the close() that blocTest performs before verify.
      verify(() => cancel(_params)).called(2);
      verify(() => download(_params)).called(1);
      expect(b.state.byId('r1:1')!.status, DownloadStatus.downloading);
    },
  );

  blocTest<DownloadsBloc, DownloadsState>(
    'delete removes the item and deletes files',
    build: build,
    seed: () => const DownloadsState(items: [downloading]),
    act: (b) => b.add(const DeleteDownloadEvent('r1:1')),
    expect: () => [const DownloadsState()],
    verify: (_) => verify(() => delete(_params)).called(1),
  );

  test('close cancels running downloads', () async {
    final b = build();
    b.add(const StartDownloadEvent(_surah, _reciter));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await b.close();
    verify(() => cancel(_params)).called(1);
  });
}
