import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/constants/storage_keys.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/memorization/data/datasources/memorization_local_datasource.dart';
import 'package:quran_audiobook/features/memorization/data/repositories/memorization_repository_impl.dart';
import 'package:quran_audiobook/features/memorization/domain/entities/memorization_entity.dart';
import 'package:quran_audiobook/features/memorization/domain/usecases/add_memorization_plan.dart';
import 'package:quran_audiobook/features/memorization/domain/usecases/get_memorization_plans.dart';
import 'package:quran_audiobook/features/memorization/domain/usecases/save_memorization_plans.dart';
import 'package:quran_audiobook/features/memorization/domain/usecases/update_memorization_status.dart';
import 'package:quran_audiobook/features/memorization/presentation/bloc/memorization/memorization_bloc.dart';

import '../fake_local_storage.dart';

class _MockGet extends Mock implements GetMemorizationPlans {}

class _MockUpdate extends Mock implements UpdateMemorizationStatus {}

class _MockAdd extends Mock implements AddMemorizationPlan {}

class _MockSave extends Mock implements SaveMemorizationPlans {}

final _m = MemorizationEntity(
  id: 'm',
  surahId: 1,
  surahName: 'Al-Fatihah',
  startAyat: 1,
  endAyat: 7,
  status: MemorizationStatus.learning,
  updatedAt: DateTime(2026),
);

void main() {
  setUpAll(() => registerFallbackValue(<MemorizationEntity>[]));

  group('MemorizationBloc', () {
    late _MockGet get;
    late _MockUpdate update;
    late _MockAdd add;
    late _MockSave save;

    setUp(() {
      get = _MockGet();
      update = _MockUpdate();
      add = _MockAdd();
      save = _MockSave();
      when(() => get()).thenReturn(Right([_m]));
      when(() => save(any())).thenAnswer((_) async => const Right(unit));
    });

    MemorizationBloc build() => MemorizationBloc(
      getPlans: get,
      updateStatus: update,
      addPlan: add,
      savePlans: save,
    );

    test('derives counts and active plan', () {
      final s = build().state;
      expect(s.memorizedCount, 0);
      expect(s.activePlan, _m);
    });

    blocTest<MemorizationBloc, MemorizationState>(
      'update status emits and persists',
      build: () {
        final done = [_m.copyWith(status: MemorizationStatus.memorized)];
        when(() => update([_m], 'm', MemorizationStatus.memorized))
            .thenReturn(done);
        return build();
      },
      act: (b) => b.add(
        const UpdateMemorizationStatusEvent('m', MemorizationStatus.memorized),
      ),
      expect: () => [
        MemorizationState(
          items: [_m.copyWith(status: MemorizationStatus.memorized)],
        ),
      ],
      verify: (_) => verify(() => save(any())).called(1),
    );

    blocTest<MemorizationBloc, MemorizationState>(
      'add plan survives a save failure',
      build: () {
        when(() => add([_m], _m)).thenReturn([_m, _m]);
        when(() => save(any()))
            .thenAnswer((_) async => const Left(CacheFailure()));
        return build();
      },
      act: (b) => b.add(AddMemorizationPlanEvent(_m)),
      expect: () => [
        MemorizationState(items: [_m, _m]),
      ],
    );
  });

  group('use cases', () {
    test('update status stamps updatedAt', () {
      final out = UpdateMemorizationStatus(clock: () => DateTime(2027))(
        [_m],
        'm',
        MemorizationStatus.practicing,
      );
      expect(out.single.status, MemorizationStatus.practicing);
      expect(out.single.updatedAt, DateTime(2027));
    });

    test('add prepends', () {
      expect(const AddMemorizationPlan()([_m], _m.copyWith()).length, 2);
    });
  });

  group('data layer', () {
    test('seeded defaults then round-trip', () async {
      final storage = FakeLocalStorage();
      final repo = MemorizationRepositoryImpl(
        MemorizationLocalDataSourceImpl(storage),
      );
      expect(repo.getPlans().getOrElse(() => []).map((e) => e.id), [
        'mem_1',
        'mem_2',
        'mem_3',
      ]);
      await repo.savePlans([_m]);
      expect(storage.data.containsKey(StorageKeys.memorization), isTrue);
      expect(repo.getPlans().getOrElse(() => []).single.props, _m.props);
    });

    test('corrupt data maps to CacheFailure', () {
      final repo = MemorizationRepositoryImpl(
        MemorizationLocalDataSourceImpl(
          FakeLocalStorage({StorageKeys.memorization: 'nope'}),
        ),
      );
      expect(repo.getPlans().fold((f) => f, (_) => null), isA<CacheFailure>());
    });
  });
}
