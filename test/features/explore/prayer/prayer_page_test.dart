import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_dashboard.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_query.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_times.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/prayer/prayer_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/prayer/prayer_state.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/ramadan/ramadan_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/prayer_page.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/ramadan_page.dart';

import '../helpers/explore_fixtures.dart';
import '../helpers/pump_sizes.dart';

class _MockPrayerCubit extends MockCubit<PrayerState> implements PrayerCubit {}

class _MockRamadanCubit extends MockCubit<RamadanState>
    implements RamadanCubit {}

void main() {
  setUpAll(() {
    setUpFonts();
    registerFallbackValue(PrayerQuery.initial);
  });

  for (final e in testSizes.entries) {
    testWidgets('PrayerPage success renders without overflow at ${e.key}', (
      tester,
    ) async {
      final cubit = _MockPrayerCubit();
      when(() => cubit.state).thenReturn(
        PrayerState(
          query: PrayerQuery.initial,
          status: PrayerStatus.success,
          dashboard: fixtureDashboard(),
        ),
      );
      when(cubit.loadIfNeeded).thenAnswer((_) async {});
      await pumpAtSize(
        tester,
        e.value,
        BlocProvider<PrayerCubit>.value(
          value: cubit,
          child: const PrayerPage(),
        ),
      );
      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('NEXT PRAYER'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Disposes the ticker timer.
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final status in [PrayerStatus.loading, PrayerStatus.failure]) {
    testWidgets('PrayerPage shows ${status.name} state', (tester) async {
      final cubit = _MockPrayerCubit();
      when(() => cubit.state).thenReturn(
        PrayerState(
          query: PrayerQuery.initial,
          status: status,
          errorMessage: 'offline',
        ),
      );
      when(cubit.loadIfNeeded).thenAnswer((_) async {});
      await pumpAtSize(
        tester,
        testSizes.values.first,
        BlocProvider<PrayerCubit>.value(
          value: cubit,
          child: const PrayerPage(),
        ),
      );
      if (status == PrayerStatus.loading) {
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      } else {
        expect(find.text('offline'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
      }
    });
  }

  testWidgets('countdown ticks every second', (tester) async {
    final cubit = _MockPrayerCubit();
    final now = DateTime.now();
    final base = fixtureDashboard();
    // Next prayer 90 s from now.
    final live = PrayerDashboard(
      prayerTimes: PrayerTimes(
        times: base.prayerTimes.times,
        datetimes: {'dhuhr': now.add(const Duration(seconds: 90))},
        nextPrayer: 'dhuhr',
        fetchedAt: now,
      ),
      qibla: base.qibla,
      moon: base.moon,
      hijriFormatted: base.hijriFormatted,
      gregorianFormatted: base.gregorianFormatted,
    );
    when(() => cubit.state).thenReturn(
      PrayerState(
        query: PrayerQuery.initial,
        status: PrayerStatus.success,
        dashboard: live,
      ),
    );
    when(cubit.loadIfNeeded).thenAnswer((_) async {});
    await pumpAtSize(
      tester,
      testSizes.values.first,
      BlocProvider<PrayerCubit>.value(value: cubit, child: const PrayerPage()),
    );
    expect(find.textContaining('in 1m'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('in 1m'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final e in testSizes.entries) {
    testWidgets('RamadanPage renders at ${e.key}', (tester) async {
      final cubit = _MockRamadanCubit();
      when(() => cubit.state).thenReturn(
        const RamadanState(
          status: RamadanStatus.success,
          timetable: fixtureRamadan,
        ),
      );
      when(() => cubit.load(any())).thenAnswer((_) async {});
      await pumpAtSize(
        tester,
        e.value,
        BlocProvider<RamadanCubit>.value(
          value: cubit,
          child: RamadanPage(query: PrayerQuery.initial),
        ),
      );
      expect(find.textContaining('Ramadan 1448 AH'), findsOneWidget);
      expect(find.textContaining('Iftar 17:49'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
