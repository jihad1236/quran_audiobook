import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/core/shared/widgets/surah_tile.dart';
import 'package:quran_audiobook/app/app.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(setUpTestApp);

  testWidgets('navigate tabs, open reader and play an Ayat', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    for (final tab in ['Quran', 'Bookmarks', 'Explore', 'Profile', 'Home']) {
      await tester.tap(find.text(tab).last);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(find.text('Quran').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(SurahTile).first);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Scrollable), findsWidgets);
    await tester.tap(find.byIcon(Icons.play_circle_fill).first);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
