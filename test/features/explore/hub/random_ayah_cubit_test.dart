import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/explore/data/models/random_ayah_model.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_random_ayah.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/hub/random_ayah_cubit.dart';

import '../helpers/explore_fixtures.dart';

class _MockGet extends Mock implements GetRandomAyah {}

void main() {
  setUpAll(() => registerFallbackValue(const NoParams()));

  test('RandomAyahModel.fromJson', () {
    final a = RandomAyahModel.fromJson({
      'surah': {'name_english': "Al-'Ankabut"},
      'verse': {
        'verse_key': '29:26',
        'arabic': 'x',
        'translations': {'sahih_international': 'tr'},
      },
    });
    expect(a.verseKey, '29:26');
    expect(a.translation, 'tr');
    expect(a.surahName, "Al-'Ankabut");
  });

  blocTest<RandomAyahCubit, RandomAyahState>(
    'refresh emits loading then ayah',
    build: () {
      final g = _MockGet();
      when(() => g(any())).thenAnswer((_) async => const Right(fixtureAyah));
      return RandomAyahCubit(g);
    },
    act: (c) => c.refresh(),
    expect: () => [
      const RandomAyahState(status: RandomAyahStatus.loading),
      const RandomAyahState(
        status: RandomAyahStatus.success,
        ayah: fixtureAyah,
      ),
    ],
  );

  blocTest<RandomAyahCubit, RandomAyahState>(
    'failure surfaces the message',
    build: () {
      final g = _MockGet();
      when(() => g(any()))
          .thenAnswer((_) async => const Left(NetworkFailure('off')));
      return RandomAyahCubit(g);
    },
    act: (c) => c.loadIfNeeded(),
    expect: () => [
      const RandomAyahState(status: RandomAyahStatus.loading),
      const RandomAyahState(
        status: RandomAyahStatus.failure,
        errorMessage: 'off',
      ),
    ],
  );
}
