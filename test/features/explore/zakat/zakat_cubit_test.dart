import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/explore/data/models/zakat_models.dart';
import 'package:quran_audiobook/features/explore/domain/entities/zakat_entities.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/calculate_ushr.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/calculate_zakat.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_zakat_nisab.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/zakat/zakat_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/zakat/zakat_state.dart';

class _MockNisab extends Mock implements GetZakatNisab {}

class _MockCalc extends Mock implements CalculateZakat {}

class _MockUshr extends Mock implements CalculateUshr {}

const _nisab = ZakatNisab(goldValue: 10197.45, silverValue: 838.95);
const _result = ZakatResult(
  aboveNisab: true,
  zakatDueFormatted: '50.00',
  note: 'note',
);

void main() {
  late _MockNisab nisab;
  late _MockCalc calc;
  late _MockUshr ushr;

  setUpAll(() {
    registerFallbackValue(
      const ZakatInput(currency: 'USD', nisabStandard: 'silver', amounts: {}),
    );
    registerFallbackValue(const UshrInput(value: 0, waterSource: 'rain'));
  });
  setUp(() {
    nisab = _MockNisab();
    calc = _MockCalc();
    ushr = _MockUshr();
  });

  ZakatCubit build() => ZakatCubit(nisab, calc, ushr);

  test('ZakatNisabModel / ZakatResultModel parse API payloads', () {
    final n = ZakatNisabModel.fromJson({
      'gold': {'monetary_value': 10197.45},
      'silver': {'monetary_value': 838.95},
    });
    expect(n.goldValue, _nisab.goldValue);
    expect(n.silverValue, _nisab.silverValue);
    final r = ZakatResultModel.fromJson({
      'above_nisab': true,
      'zakat_due_formatted': '50.00',
      'note': 'note',
    });
    expect(r.aboveNisab, isTrue);
    expect(r.zakatDueFormatted, '50.00');
  });

  blocTest<ZakatCubit, ZakatState>(
    'loadNisab success emits nisab',
    build: () {
      when(() => nisab(any())).thenAnswer((_) async => const Right(_nisab));
      return build();
    },
    act: (c) => c.loadNisab(),
    expect: () => [const ZakatState(nisab: _nisab)],
  );

  blocTest<ZakatCubit, ZakatState>(
    'loadNisab failure stays silent',
    build: () {
      when(() => nisab(any()))
          .thenAnswer((_) async => const Left(ServerFailure()));
      return build();
    },
    act: (c) => c.loadNisab(),
    expect: () => <ZakatState>[],
  );

  blocTest<ZakatCubit, ZakatState>(
    'setCurrency reloads nisab for that currency',
    build: () {
      when(() => nisab(any())).thenAnswer((_) async => const Right(_nisab));
      return build();
    },
    act: (c) => c.setCurrency('BDT'),
    verify: (c) {
      verify(() => nisab('BDT')).called(1);
      expect(c.state.currency, 'BDT');
    },
  );

  blocTest<ZakatCubit, ZakatState>(
    'calculate parses fields, skips blanks, emits result',
    build: () {
      when(() => calc(any())).thenAnswer((_) async => const Right(_result));
      return build();
    },
    act: (c) =>
        c.calculate({'cash': ' 2000 ', 'stocks': '', 'gold_grams': 'x'}),
    expect: () => [
      const ZakatState(calculating: true),
      const ZakatState(result: _result),
    ],
    verify: (_) => verify(
      () => calc(
        const ZakatInput(
          currency: 'USD',
          nisabStandard: 'silver',
          amounts: {'cash': 2000, 'gold_grams': 0},
        ),
      ),
    ).called(1),
  );

  blocTest<ZakatCubit, ZakatState>(
    'calculate failure shows message',
    build: () {
      when(() => calc(any()))
          .thenAnswer((_) async => const Left(ServerFailure('bad')));
      return build();
    },
    act: (c) => c.calculate({}),
    expect: () => [
      const ZakatState(calculating: true),
      const ZakatState(errorMessage: 'Could not calculate: bad'),
    ],
  );

  blocTest<ZakatCubit, ZakatState>(
    'calculateUshr uses the chosen water source',
    build: () {
      when(() => ushr(any())).thenAnswer(
        (_) async => const Right(UshrResult(zakatDue: 50, rate: '5%')),
      );
      return build();
    },
    act: (c) {
      c.setWaterSource('irrigation');
      return c.calculateUshr('1000');
    },
    verify: (c) {
      verify(
        () => ushr(const UshrInput(value: 1000, waterSource: 'irrigation')),
      ).called(1);
      expect(c.state.ushrResult?.rate, '5%');
    },
  );
}
