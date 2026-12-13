import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'package:quran_audiobook/features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import 'package:quran_audiobook/features/downloads/presentation/bloc/downloads/downloads_bloc.dart';
import 'package:quran_audiobook/features/goals/presentation/bloc/goals_cubit.dart';
import 'package:quran_audiobook/features/home/presentation/bloc/home_cubit.dart';
import 'package:quran_audiobook/features/home/presentation/pages/home_page.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class MockGoalsCubit extends MockCubit<GoalsState> implements GoalsCubit {}

class MockLibraryBloc extends MockBloc<QuranLibraryEvent, QuranLibraryState>
    implements QuranLibraryBloc {}

class MockDownloadsBloc extends MockBloc<DownloadsEvent, DownloadsState>
    implements DownloadsBloc {}

class MockAudioBloc extends MockBloc<AudioPlayerEvent, AudioPlayerState>
    implements AudioPlayerBloc {}

class MockBookmarksBloc extends MockBloc<BookmarksEvent, BookmarksState>
    implements BookmarksBloc {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final surahs = [
    for (var i = 1; i <= 6; i++)
      SurahEntity(
        id: i,
        nameArabic: 'س$i',
        nameEnglish: 'S$i',
        nameBangla: '',
        revelationType: RevelationType.makki,
        totalAyat: 7,
        isFeatured: true,
      ),
  ];
  const ayat = AyatEntity(
    id: 5,
    surahId: 1,
    ayatNumber: 5,
    arabicText: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    transliteration: '',
    englishTranslation: 'You alone we worship.',
    banglaTranslation: '',
  );

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('HomePage renders without overflow at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final home = MockHomeCubit();
      when(
        () => home.state,
      ).thenReturn(const HomeState(status: HomeStatus.loaded, dailyAyat: ayat));
      final goals = MockGoalsCubit();
      when(() => goals.state).thenReturn(const GoalsState());
      final library = MockLibraryBloc();
      when(() => library.state).thenReturn(
        QuranLibraryState(allSurahs: surahs, filteredSurahs: surahs),
      );
      final downloads = MockDownloadsBloc();
      when(() => downloads.state).thenReturn(const DownloadsState());
      final audio = MockAudioBloc();
      when(() => audio.state).thenReturn(const AudioPlayerState());
      final bookmarks = MockBookmarksBloc();
      when(() => bookmarks.state).thenReturn(const BookmarksState());

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<HomeCubit>.value(value: home),
            BlocProvider<GoalsCubit>.value(value: goals),
            BlocProvider<QuranLibraryBloc>.value(value: library),
            BlocProvider<DownloadsBloc>.value(value: downloads),
            BlocProvider<AudioPlayerBloc>.value(value: audio),
            BlocProvider<BookmarksBloc>.value(value: bookmarks),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('DAILY AYAH'), findsOneWidget);
    });
  }
}
