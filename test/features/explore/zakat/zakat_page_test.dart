import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/explore/domain/entities/zakat_entities.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/zakat/zakat_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/zakat/zakat_state.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/zakat_page.dart';

import '../helpers/pump_sizes.dart';

class _MockZakatCubit extends MockCubit<ZakatState> implements ZakatCubit {}

void main() {
  setUpAll(setUpFonts);

  for (final e in testSizes.entries) {
    testWidgets('ZakatPage renders without overflow at ${e.key}', (
      tester,
    ) async {
      final cubit = _MockZakatCubit();
      when(() => cubit.state).thenReturn(
        const ZakatState(
          nisab: ZakatNisab(goldValue: 10197.45, silverValue: 838.95),
          result: ZakatResult(
            aboveNisab: true,
            zakatDueFormatted: '50.00',
            note: 'Held for a lunar year.',
          ),
        ),
      );
      when(cubit.loadNisab).thenAnswer((_) async {});
      await pumpAtSize(
        tester,
        e.value,
        BlocProvider<ZakatCubit>.value(value: cubit, child: const ZakatPage()),
      );
      expect(find.text('Zakat calculator'), findsOneWidget);
      expect(find.textContaining('Gold (85 g): 10197.45'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('typing does not touch the cubit; Calculate sends field text', (
    tester,
  ) async {
    final cubit = _MockZakatCubit();
    when(() => cubit.state).thenReturn(const ZakatState());
    when(cubit.loadNisab).thenAnswer((_) async {});
    when(() => cubit.calculate(any())).thenAnswer((_) async {});
    await pumpAtSize(
      tester,
      testSizes.values.first,
      BlocProvider<ZakatCubit>.value(value: cubit, child: const ZakatPage()),
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Cash & savings'),
      '2000',
    );
    await tester.pump();
    verifyNever(() => cubit.calculate(any()));
    await tester.tap(find.text('Calculate Zakat'));
    final captured =
        verify(() => cubit.calculate(captureAny())).captured.single
            as Map<String, String>;
    expect(captured['cash'], '2000');
  });
}
