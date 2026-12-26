import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/hub/random_ayah_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/explore_hub_page.dart';

import '../helpers/explore_fixtures.dart';
import '../helpers/pump_sizes.dart';

class _MockCubit extends MockCubit<RandomAyahState>
    implements RandomAyahCubit {}

void main() {
  setUpAll(setUpFonts);

  test('columnsFor picks 2/3/4 columns by width', () {
    expect(ExploreHubPage.columnsFor(390), 2);
    expect(ExploreHubPage.columnsFor(820), 3);
    expect(ExploreHubPage.columnsFor(1440), 4);
  });

  for (final e in testSizes.entries) {
    testWidgets('ExploreHubPage renders without overflow at ${e.key}', (
      tester,
    ) async {
      final cubit = _MockCubit();
      when(() => cubit.state).thenReturn(
        const RandomAyahState(
          status: RandomAyahStatus.success,
          ayah: fixtureAyah,
        ),
      );
      when(cubit.loadIfNeeded).thenAnswer((_) async {});
      await pumpAtSize(
        tester,
        e.value,
        BlocProvider<RandomAyahCubit>.value(
          value: cubit,
          child: const ExploreHubPage(),
        ),
      );
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('AYAH OF THE MOMENT'), findsOneWidget);
      expect(find.text('And Lot believed him.'), findsOneWidget);
      expect(find.text('Prayer Times'), findsOneWidget);
      expect(find.text('Ramadan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hub shows retry on failure', (tester) async {
    final cubit = _MockCubit();
    when(() => cubit.state).thenReturn(
      const RandomAyahState(
        status: RandomAyahStatus.failure,
        errorMessage: 'offline',
      ),
    );
    when(cubit.loadIfNeeded).thenAnswer((_) async {});
    when(cubit.refresh).thenAnswer((_) async {});
    await pumpAtSize(
      tester,
      testSizes.values.first,
      BlocProvider<RandomAyahCubit>.value(
        value: cubit,
        child: const ExploreHubPage(),
      ),
    );
    await tester.tap(find.text('Retry'));
    verify(cubit.refresh).called(1);
  });
}
