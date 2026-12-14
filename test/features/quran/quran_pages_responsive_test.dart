import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/app/app.dart';
import 'package:quran_audiobook/app/di/injection_container.dart';
import 'package:quran_audiobook/core/constants/storage_keys.dart';
import 'package:quran_audiobook/core/storage/local_storage.dart';
import 'package:quran_audiobook/core/shared/widgets/surah_tile.dart';
import 'package:quran_audiobook/features/quran/domain/repositories/quran_repository.dart';

import '../../helpers/test_app.dart';
import 'fake_quran_repository.dart';

/// Jumps straight to the Quran tab (skipping Home, which is not under test).
Future<void> _openQuranTab(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(RouteNames.quran);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() async {
    await setUpTestApp();
    // The router guard sends first-launch users to onboarding.
    await sl<LocalStorage>().setString(StorageKeys.onboardingDone, '1');
    // Keep the transient top reminder out of layout/tap tests.
    await sl<LocalStorage>().setString(StorageKeys.reminderShown, "3");
    sl
      ..unregister<QuranRepository>()
      ..registerLazySingleton<QuranRepository>(FakeQuranRepository.new);
  });

  const sizes = {
    'phone': Size(390, 844),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };

  for (final e in sizes.entries) {
    testWidgets('library, reader and search have no overflow (${e.key})', (
      tester,
    ) async {
      tester.view
        ..physicalSize = e.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _openQuranTab(tester);
      expect(find.byType(SurahTile), findsWidgets);
      expect(tester.takeException(), isNull);

      // Reader
      await tester.tap(find.byType(SurahTile).first);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Scrollable), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pump(const Duration(seconds: 1));

      // Search
      await tester.tap(find.byIcon(Icons.search_rounded).first);
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), 'mercy');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
