import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_location.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_query.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_prayer_dashboard.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_ramadan_timetable.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/prayer/prayer_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/prayer/prayer_state.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/ramadan/ramadan_cubit.dart';

import '../helpers/explore_fixtures.dart';

class _MockGetDashboard extends Mock implements GetPrayerDashboard {}

class _MockGetRamadan extends Mock implements GetRamadanTimetable {}

void main() {
  setUpAll(() {
    registerFallbackValue(PrayerQuery.initial);
    registerFallbackValue(RamadanParams(PrayerQuery.initial, 2027));
  });

  group('PrayerCubit', () {
    late _MockGetDashboard getDashboard;
    setUp(() => getDashboard = _MockGetDashboard());

    blocTest<PrayerCubit, PrayerState>(
      'load emits loading then success',
      build: () {
        when(() => getDashboard(any()))
            .thenAnswer((_) async => Right(fixtureDashboard()));
        return PrayerCubit(getDashboard);
      },
      act: (c) => c.load(),
      expect: () => [
        isA<PrayerState>().having(
          (s) => s.status,
          'status',
          PrayerStatus.loading,
        ),
        isA<PrayerState>()
            .having((s) => s.status, 'status', PrayerStatus.success)
            .having((s) => s.dashboard, 'dashboard', fixtureDashboard()),
      ],
    );

    blocTest<PrayerCubit, PrayerState>(
      'load emits failure message',
      build: () {
        when(() => getDashboard(any()))
            .thenAnswer((_) async => const Left(NetworkFailure('offline')));
        return PrayerCubit(getDashboard);
      },
      act: (c) => c.load(),
      expect: () => [
        isA<PrayerState>().having(
          (s) => s.status,
          'status',
          PrayerStatus.loading,
        ),
        isA<PrayerState>()
            .having((s) => s.status, 'status', PrayerStatus.failure)
            .having((s) => s.errorMessage, 'message', 'offline'),
      ],
    );

    blocTest<PrayerCubit, PrayerState>(
      'selecting a city updates the query and reloads with it',
      build: () {
        when(() => getDashboard(any()))
            .thenAnswer((_) async => Right(fixtureDashboard()));
        return PrayerCubit(getDashboard);
      },
      act: (c) => c.selectLocation(prayerLocations[1]),
      verify: (c) {
        expect(c.state.query.location.name, 'Makkah');
        verify(
          () => getDashboard(
            PrayerQuery.initial.copyWith(location: prayerLocations[1]),
          ),
        ).called(1);
      },
    );

    blocTest<PrayerCubit, PrayerState>(
      'loadIfNeeded does nothing after the first request',
      build: () {
        when(() => getDashboard(any()))
            .thenAnswer((_) async => Right(fixtureDashboard()));
        return PrayerCubit(getDashboard);
      },
      act: (c) async {
        await c.loadIfNeeded();
        await c.loadIfNeeded();
      },
      verify: (_) => verify(() => getDashboard(any())).called(1),
    );
  });

  group('PrayerCubit device location', () {
    const here = PrayerLocation('My location', 24.894, 91.869, 'Asia/Dhaka');
    late _MockGetDashboard getDashboard;
    setUp(() {
      getDashboard = _MockGetDashboard();
      when(() => getDashboard(any()))
          .thenAnswer((_) async => Right(fixtureDashboard()));
    });

    blocTest<PrayerCubit, PrayerState>(
      'the first load uses where the device is',
      build: () => PrayerCubit(getDashboard, locate: () async => here),
      act: (c) => c.loadIfNeeded(),
      verify: (c) {
        expect(c.state.query.location, here);
        verify(() => getDashboard(PrayerQuery.initial.copyWith(location: here)))
            .called(1);
      },
    );

    blocTest<PrayerCubit, PrayerState>(
      'keeps the default city when the position is unknown',
      build: () => PrayerCubit(getDashboard, locate: () async => null),
      act: (c) => c.loadIfNeeded(),
      verify: (c) => expect(c.state.query, PrayerQuery.initial),
    );
  });

  group('RamadanCubit', () {
    late _MockGetRamadan getRamadan;
    setUp(() => getRamadan = _MockGetRamadan());

    blocTest<RamadanCubit, RamadanState>(
      'loads the timetable for the current year',
      build: () {
        when(() => getRamadan(any()))
            .thenAnswer((_) async => const Right(fixtureRamadan));
        return RamadanCubit(getRamadan, clock: () => DateTime(2027, 1, 1));
      },
      act: (c) => c.load(PrayerQuery.initial),
      expect: () => [
        const RamadanState(status: RamadanStatus.loading),
        const RamadanState(
          status: RamadanStatus.success,
          timetable: fixtureRamadan,
        ),
      ],
      verify: (_) =>
          verify(() => getRamadan(RamadanParams(PrayerQuery.initial, 2027)))
              .called(1),
    );

    blocTest<RamadanCubit, RamadanState>(
      'failure then retry',
      build: () {
        when(() => getRamadan(any()))
            .thenAnswer((_) async => const Left(ServerFailure('boom')));
        return RamadanCubit(getRamadan);
      },
      act: (c) async {
        await c.load(PrayerQuery.initial);
        await c.retry();
      },
      verify: (c) {
        expect(c.state.status, RamadanStatus.failure);
        expect(c.state.errorMessage, 'boom');
        verify(() => getRamadan(any())).called(2);
      },
    );
  });
}
