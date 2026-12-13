import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/app/theme/app_theme.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/cancel_surah_download.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/delete_download.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/download_surah.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/get_completed_downloads.dart';
import 'package:quran_audiobook/features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import 'package:quran_audiobook/features/downloads/presentation/pages/downloads_page.dart';
import 'package:quran_audiobook/features/quran/domain/entities/reciter_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';

class _MockPlayer extends MockBloc<AudioPlayerEvent, AudioPlayerState>
    implements AudioPlayerBloc {}

class _MockLibrary extends MockBloc<QuranLibraryEvent, QuranLibraryState>
    implements QuranLibraryBloc {}

class _MockGetCompleted extends Mock implements GetCompletedDownloads {}

class _MockDownloadSurah extends Mock implements DownloadSurah {}

class _MockCancel extends Mock implements CancelSurahDownload {}

class _MockDelete extends Mock implements DeleteDownload {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const NoParams());
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final getCompleted = _MockGetCompleted();
    when(() => getCompleted(any())).thenAnswer(
      (_) async => const Right([
        DownloadItemEntity(
          id: 'r1:2',
          surahId: 2,
          surahName: 'Al-Baqarah',
          reciterId: 'r1',
          reciterName: 'Reciter One',
          totalMb: 12.3,
          progress: 1,
          status: DownloadStatus.completed,
        ),
      ]),
    );
    final bloc = DownloadsBloc(
      getCompletedDownloads: getCompleted,
      downloadSurah: _MockDownloadSurah(),
      cancelSurahDownload: _MockCancel(),
      deleteDownload: _MockDelete(),
    );
    addTearDown(bloc.close);

    final player = _MockPlayer();
    whenListen(
      player,
      const Stream<AudioPlayerState>.empty(),
      initialState: const AudioPlayerState(
        selectedReciter: ReciterEntity(
          id: 'r1',
          name: 'Reciter One',
          style: 'Murattal',
          description: '',
        ),
      ),
    );
    final library = _MockLibrary();
    whenListen(
      library,
      const Stream<QuranLibraryState>.empty(),
      initialState: QuranLibraryState(
        allSurahs: [
          for (var i = 1; i <= 20; i++)
            SurahEntity(
              id: i,
              nameArabic: '',
              nameEnglish: 'Surah $i',
              nameBangla: '',
              revelationType: RevelationType.makki,
              totalAyat: 10,
            ),
        ],
      ),
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<DownloadsBloc>.value(value: bloc),
              BlocProvider<AudioPlayerBloc>.value(value: player),
              BlocProvider<QuranLibraryBloc>.value(value: library),
            ],
            child: const DownloadsPage(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('renders at ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      await pumpAt(tester, size);
      expect(find.text('Downloads'), findsOneWidget);
      expect(find.text('Al-Baqarah'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
