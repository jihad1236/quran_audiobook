import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/home/domain/usecases/get_daily_ayah.dart';
import 'package:quran_audiobook/features/home/presentation/bloc/home_cubit.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_surah_ayats.dart';

class MockGetDailyAyah extends Mock implements GetDailyAyah {}

class MockGetSurahAyats extends Mock implements GetSurahAyats {}

AyatEntity _ayat(int n) => AyatEntity(
  id: n,
  surahId: 1,
  ayatNumber: n,
  arabicText: 'ar$n',
  transliteration: '',
  englishTranslation: 'en$n',
  banglaTranslation: '',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetSurahAyatsParams(1));
  });

  group('HomeCubit', () {
    late MockGetDailyAyah useCase;
    setUp(() => useCase = MockGetDailyAyah());

    blocTest<HomeCubit, HomeState>(
      'emits loaded with the daily ayah',
      build: () {
        when(() => useCase(any())).thenAnswer((_) async => Right(_ayat(5)));
        return HomeCubit(useCase);
      },
      act: (c) => c.load(),
      expect: () => [HomeState(status: HomeStatus.loaded, dailyAyat: _ayat(5))],
    );

    blocTest<HomeCubit, HomeState>(
      'emits failure when the use case fails',
      build: () {
        when(() => useCase(any()))
            .thenAnswer((_) async => const Left(NetworkFailure()));
        return HomeCubit(useCase);
      },
      act: (c) => c.load(),
      expect: () => const [HomeState(status: HomeStatus.failure)],
    );
  });

  group('GetDailyAyah', () {
    late MockGetSurahAyats ayats;
    setUp(() => ayats = MockGetSurahAyats());

    test('returns the ayah at index 4 of surah 1', () async {
      when(
        () => ayats(any()),
      ).thenAnswer((_) async => Right([for (var i = 1; i <= 7; i++) _ayat(i)]));
      final result = await GetDailyAyah(ayats)(const NoParams());
      expect(result, Right<Failure, AyatEntity>(_ayat(5)));
    });

    test('propagates failure', () async {
      when(() => ayats(any()))
          .thenAnswer((_) async => const Left(ServerFailure()));
      final result = await GetDailyAyah(ayats)(const NoParams());
      expect(result.isLeft(), isTrue);
    });

    test('fails on empty list', () async {
      when(() => ayats(any())).thenAnswer((_) async => const Right([]));
      final result = await GetDailyAyah(ayats)(const NoParams());
      expect(result.isLeft(), isTrue);
    });
  });
}
