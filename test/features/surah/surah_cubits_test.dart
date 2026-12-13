import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/tafsir_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/word_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/ayah_ref_params.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_similar_verses.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_surah_ayats.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_tafsir.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_words.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/load_status.dart';
import 'package:quran_audiobook/features/surah/presentation/bloc/ayat_insights_cubit.dart';
import 'package:quran_audiobook/features/surah/presentation/bloc/surah_reader_cubit.dart';

class _MockGetAyats extends Mock implements GetSurahAyats {}

class _MockGetTafsir extends Mock implements GetTafsir {}

class _MockGetWords extends Mock implements GetWords {}

class _MockGetSimilar extends Mock implements GetSimilarVerses {}

void main() {
  setUpAll(() {
    registerFallbackValue(const GetSurahAyatsParams(1));
    registerFallbackValue(const GetTafsirParams('k', 1, 1));
    registerFallbackValue(const AyahRefParams(1, 1));
  });

  group('SurahReaderCubit', () {
    late _MockGetAyats getAyats;
    const ayat = AyatEntity(
      id: 1001,
      surahId: 1,
      ayatNumber: 1,
      arabicText: 'a',
      transliteration: 't',
      englishTranslation: 'e',
      banglaTranslation: 'b',
    );
    setUp(() => getAyats = _MockGetAyats());

    blocTest<SurahReaderCubit, SurahReaderState>(
      'load success',
      setUp: () =>
          when(() => getAyats(const GetSurahAyatsParams(1)))
              .thenAnswer((_) async => const Right([ayat])),
      build: () => SurahReaderCubit(getSurahAyats: getAyats),
      act: (c) => c.load(1),
      expect: () => const [
        SurahReaderState(status: LoadStatus.loading),
        SurahReaderState(status: LoadStatus.success, ayats: [ayat]),
      ],
    );

    blocTest<SurahReaderCubit, SurahReaderState>(
      'load failure',
      setUp: () =>
          when(() => getAyats(any()))
              .thenAnswer((_) async => const Left(ServerFailure('x'))),
      build: () => SurahReaderCubit(getSurahAyats: getAyats),
      act: (c) => c.load(1),
      expect: () => const [
        SurahReaderState(status: LoadStatus.loading),
        SurahReaderState(status: LoadStatus.failure, error: 'x'),
      ],
    );
  });

  group('AyatInsightsCubit', () {
    late _MockGetTafsir getTafsir;
    late _MockGetWords getWords;
    late _MockGetSimilar getSimilar;
    setUp(() {
      getTafsir = _MockGetTafsir();
      getWords = _MockGetWords();
      getSimilar = _MockGetSimilar();
    });

    AyatInsightsCubit build() => AyatInsightsCubit(
      getTafsir: getTafsir,
      getWords: getWords,
      getSimilarVerses: getSimilar,
    );

    blocTest<AyatInsightsCubit, AyatInsightsState>(
      'tafsir success',
      setUp: () => when(() => getTafsir(any())).thenAnswer(
        (_) async => const Right(TafsirEntity(sourceKey: 'k', text: 't')),
      ),
      build: build,
      act: (c) => c.loadTafsir('k', 1, 1),
      verify: (c) {
        expect(c.state.tafsir.status, LoadStatus.success);
        expect(c.state.tafsir.data?.text, 't');
      },
    );

    blocTest<AyatInsightsCubit, AyatInsightsState>(
      'words failure',
      setUp: () =>
          when(() => getWords(any()))
              .thenAnswer((_) async => const Left(NetworkFailure())),
      build: build,
      act: (c) => c.loadWords(1, 1),
      verify: (c) => expect(c.state.words.status, LoadStatus.failure),
    );

    blocTest<AyatInsightsCubit, AyatInsightsState>(
      'similar success',
      setUp: () =>
          when(() => getSimilar(any()))
              .thenAnswer((_) async => const Right([])),
      build: build,
      act: (c) => c.loadSimilar(1, 1),
      verify: (c) {
        expect(c.state.similar.status, LoadStatus.success);
        expect(c.state.similar.data, isEmpty);
      },
    );

    test(
      'a slow older tafsir response does not overwrite a newer one',
      () async {
        final slow = Future<dynamic>.delayed(
          const Duration(milliseconds: 30),
          () => const Right<Failure, TafsirEntity>(
            TafsirEntity(sourceKey: 'a', text: 'old'),
          ),
        );
        when(
          () => getTafsir(const GetTafsirParams('a', 1, 1)),
        ).thenAnswer((_) async => (await slow) as Right<Failure, TafsirEntity>);
        when(() => getTafsir(const GetTafsirParams('b', 1, 1))).thenAnswer(
          (_) async => const Right(TafsirEntity(sourceKey: 'b', text: 'new')),
        );
        final c = build();
        final first = c.loadTafsir('a', 1, 1);
        await c.loadTafsir('b', 1, 1);
        await first;
        expect(c.state.tafsir.data?.text, 'new');
        await c.close();
      },
    );
  });

  test('WordEntity equality', () {
    expect(
      const WordEntity(arabic: 'a', transliteration: 't', translation: 'x'),
      const WordEntity(arabic: 'a', transliteration: 't', translation: 'x'),
    );
  });
}
