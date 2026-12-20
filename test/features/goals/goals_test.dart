import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/constants/storage_keys.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/goals/data/datasources/goals_local_datasource.dart';
import 'package:quran_audiobook/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:quran_audiobook/features/goals/domain/entities/goals_snapshot_entity.dart';
import 'package:quran_audiobook/features/goals/domain/usecases/get_goals.dart';
import 'package:quran_audiobook/features/goals/domain/usecases/increment_goal.dart';
import 'package:quran_audiobook/features/goals/domain/usecases/save_goals.dart';
import 'package:quran_audiobook/features/goals/domain/usecases/update_reading_position.dart';
import 'package:quran_audiobook/features/goals/presentation/bloc/goals_cubit.dart';

import '../fake_local_storage.dart';

class _MockGet extends Mock implements GetGoals {}

class _MockInc extends Mock implements IncrementGoal {}

class _MockPos extends Mock implements UpdateReadingPosition {}

class _MockSave extends Mock implements SaveGoals {}

class _FakeSnapshot extends Fake implements GoalsSnapshotEntity {}

class _FakeParams extends Fake implements UpdateReadingPositionParams {}

const _seed = GoalsLocalDataSourceImpl.defaultGoals;

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeSnapshot());
    registerFallbackValue(_FakeParams());
  });

  group('GoalsCubit', () {
    late _MockGet get;
    late _MockInc inc;
    late _MockPos pos;
    late _MockSave save;

    setUp(() {
      get = _MockGet();
      inc = _MockInc();
      pos = _MockPos();
      save = _MockSave();
      when(() => get()).thenReturn(const Right(_seed));
      when(() => save(any())).thenAnswer((_) async => const Right(unit));
    });

    GoalsCubit build() => GoalsCubit(
      getGoals: get,
      incrementGoal: inc,
      updateReadingPosition: pos,
      saveGoals: save,
    );

    test('initial state equals the loaded snapshot', () {
      final s = build().state;
      expect(s.streakDays, 0);
      expect(s.ayatReadToday, 0);
      expect(s.readingProgress.surahId, 1);
    });

    test('recordListeningSeconds accumulates minutes, weekly history, and streak', () {
      final now = DateTime(2026, 6, 15, 10, 0);
      final cubit = GoalsCubit(
        getGoals: get,
        incrementGoal: inc,
        updateReadingPosition: pos,
        saveGoals: save,
        clock: () => now,
      );
      cubit.recordListeningSeconds(40);
      expect(cubit.state.listeningMinutesToday, 0);
      expect(cubit.state.listeningRemainderSeconds, 40);
      expect(cubit.state.streakDays, 1);

      cubit.recordListeningSeconds(35);
      expect(cubit.state.listeningMinutesToday, 1);
      expect(cubit.state.listeningRemainderSeconds, 15);
      expect(cubit.state.weeklyListeningMinutes['2026-06-15'], 1);
      expect(
        cubit.state.goals.firstWhere((g) => g.id == 'goal_listen').currentValue,
        1,
      );
      verify(() => save(any())).called(2);
    });

    test('recordMemorizedAyats increments memorization goal and streak', () {
      final cubit = GoalsCubit(
        getGoals: get,
        incrementGoal: inc,
        updateReadingPosition: pos,
        saveGoals: save,
        clock: () => DateTime(2026, 6, 15),
      );
      cubit.recordMemorizedAyats(3);
      expect(
        cubit.state.goals.firstWhere((g) => g.id == 'goal_memo').currentValue,
        3,
      );
      expect(cubit.state.streakDays, 1);
      verify(() => save(any())).called(1);
    });

    test('daily rollover resets daily counters and preserves consecutive streak', () {
      final yesterdaySnapshot = _seed.copyWith(
        ayatReadToday: 10,
        listeningMinutesToday: 15,
        streakDays: 4,
        lastActiveDate: '2026-06-14',
        weeklyListeningMinutes: const {'2026-06-14': 15},
      );
      when(() => get()).thenReturn(Right(yesterdaySnapshot));
      final cubit = GoalsCubit(
        getGoals: get,
        incrementGoal: inc,
        updateReadingPosition: pos,
        saveGoals: save,
        clock: () => DateTime(2026, 6, 15),
      );
      expect(cubit.state.ayatReadToday, 0);
      expect(cubit.state.listeningMinutesToday, 0);
      expect(cubit.state.streakDays, 4);
      expect(cubit.state.weeklyListeningMinutes['2026-06-14'], 15);

      cubit.recordListeningSeconds(60);
      expect(cubit.state.streakDays, 5);
      expect(cubit.state.lastActiveDate, '2026-06-15');
    });

    blocTest<GoalsCubit, GoalsState>(
      'incrementGoal emits and persists',
      build: () {
        when(() => inc(any(), 'goal_ayat'))
            .thenReturn(_seed.copyWith(ayatReadToday: 12));
        return build();
      },
      act: (c) => c.incrementGoal('goal_ayat'),
      expect: () => [
        GoalsState.fromSnapshot(_seed.copyWith(ayatReadToday: 12)),
      ],
      verify: (_) => verify(() => save(any())).called(1),
    );

    blocTest<GoalsCubit, GoalsState>(
      'updateReadingPosition survives save failure',
      build: () {
        when(() => pos(any())).thenReturn(_seed.copyWith(ayatReadToday: 12));
        when(() => save(any()))
            .thenAnswer((_) async => const Left(CacheFailure()));
        return build();
      },
      act: (c) => c.updateReadingPosition(
        surahId: 2,
        surahName: 'Al-Baqarah',
        ayatNumber: 3,
        totalAyatInSurah: 286,
      ),
      expect: () => [isA<GoalsState>()],
    );
  });

  group('use cases', () {
    test('increment clamps at target', () {
      GoalsSnapshotEntity s = _seed;
      for (var i = 0; i < 10; i++) {
        s = const IncrementGoal()(s, 'goal_memo');
      }
      expect(s.goals.firstWhere((g) => g.id == 'goal_memo').currentValue, 5);
    });

    test('reading position bumps ayatReadToday and keeps reciter', () {
      final s = const UpdateReadingPosition()(
        UpdateReadingPositionParams(
          current: _seed,
          surahId: 2,
          surahName: 'Al-Baqarah',
          ayatNumber: 3,
          totalAyatInSurah: 286,
        ),
      );
      expect(s.ayatReadToday, 1);
      expect(s.readingProgress.surahId, 2);
      expect(s.readingProgress.reciterName, _seed.readingProgress.reciterName);
    });
  });

  group('data layer', () {
    test('defaults then round-trip', () async {
      final storage = FakeLocalStorage();
      final repo = GoalsRepositoryImpl(GoalsLocalDataSourceImpl(storage));
      expect(
        repo.getGoals().getOrElse(() => _FakeSnapshot()).props,
        _seed.props,
      );
      final GoalsSnapshotEntity changed = _seed.copyWith(
        streakDays: 10,
        lastActiveDate: '2026-06-15',
        listeningRemainderSeconds: 42,
        weeklyListeningMinutes: const {'2026-06-15': 12},
      );
      await repo.saveGoals(changed);
      expect(storage.data.containsKey(StorageKeys.goals), isTrue);
      expect(
        repo.getGoals().getOrElse(() => _FakeSnapshot()).props,
        changed.props,
      );
    });

    test('corrupt data maps to CacheFailure', () {
      final repo = GoalsRepositoryImpl(
        GoalsLocalDataSourceImpl(FakeLocalStorage({StorageKeys.goals: '[]'})),
      );
      expect(repo.getGoals().fold((f) => f, (_) => null), isA<CacheFailure>());
    });
  });
}
