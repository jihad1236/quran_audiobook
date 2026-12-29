import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/app/di/injection_container.dart';
import 'package:quran_audiobook/features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'package:quran_audiobook/features/audio_player/presentation/pages/audio_player_page.dart';
import 'package:quran_audiobook/features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/ayah_ref_params.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_words.dart';

class MockPlayerBloc extends MockBloc<AudioPlayerEvent, AudioPlayerState>
    implements AudioPlayerBloc {}

class MockGetWords extends Mock implements GetWords {}

class MockBookmarksBloc extends MockBloc<BookmarksEvent, BookmarksState>
    implements BookmarksBloc {}

const _surah = SurahEntity(
  id: 1,
  nameArabic: 'الفاتحة',
  nameEnglish: 'Al-Fatihah',
  nameBangla: 'ফা',
  revelationType: RevelationType.makki,
  totalAyat: 7,
);

const _ayat = AyatEntity(
  id: 1,
  surahId: 1,
  ayatNumber: 1,
  arabicText: 'a',
  transliteration: 't',
  englishTranslation: 'e',
  banglaTranslation: 'b',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const AyahRefParams(1, 1));
    final words = MockGetWords();
    when(() => words(any())).thenAnswer((_) async => const Right([]));
    sl.registerSingleton<GetWords>(words);
  });

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    for (final playing in [false, true]) {
      testWidgets('player page lays out at $size playing=$playing', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final player = MockPlayerBloc();
        final state = playing
            ? const AudioPlayerState(currentSurah: _surah, ayats: [_ayat])
            : const AudioPlayerState();
        when(() => player.state).thenReturn(state);
        final bookmarks = MockBookmarksBloc();
        when(() => bookmarks.state).thenReturn(const BookmarksState());

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AudioPlayerBloc>.value(value: player),
              BlocProvider<BookmarksBloc>.value(value: bookmarks),
            ],
            child: const MaterialApp(home: AudioPlayerPage()),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        if (size.width > 700 && playing) {
          final w = tester.getSize(find.byType(AudioPlayerPage)).width;
          expect(w, size.width);
        }
      });
    }
  }
}
