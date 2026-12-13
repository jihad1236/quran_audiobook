import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/theme/app_theme.dart';
import 'package:quran_audiobook/core/shared/widgets/async_view.dart';
import 'package:quran_audiobook/core/shared/widgets/quran_mini_player.dart';
import 'package:quran_audiobook/core/shared/widgets/surah_tile.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // google_fonts cannot load fonts in hermetic tests; ignore only that error.
  setUp(() {
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('google_fonts')) return;
      original?.call(d);
    };
    addTearDown(() => FlutterError.onError = original);
  });

  const sizes = [Size(360, 640), Size(1440, 900)];

  Future<void> pump(WidgetTester t, Size size, Widget child) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: size.width > 800 ? 760 : size.width,
              child: child,
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  for (final size in sizes) {
    testWidgets('SurahTile renders at $size', (t) async {
      await pump(
        t,
        size,
        SurahTile(
          number: 2,
          arabicName: 'البقرة',
          englishName: 'Al-Baqarah',
          banglaName: 'আল-বাকারাহ',
          revelationType: 'Medinan',
          ayatCount: 286,
          onTap: () {},
          onPlay: () {},
          onFavorite: () {},
        ),
      );
      expect(
        find.text('Al-Baqarah  ·  আল-বাকারাহ', findRichText: true),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('QuranMiniPlayer renders at $size', (t) async {
      var toggled = 0;
      await pump(
        t,
        size,
        QuranMiniPlayer(
          title: 'Al-Fatihah',
          subtitle: 'Mishary',
          isPlaying: false,
          progress: 0.4,
          onPlayPause: () => toggled++,
        ),
      );
      await t.tap(find.byIcon(Icons.play_arrow_rounded));
      expect(toggled, 1);
      expect(t.takeException(), isNull);
    });

    testWidgets('AsyncView loads once, retries on error at $size', (t) async {
      var calls = 0;
      await pump(
        t,
        size,
        AsyncView<String>(
          load: () async {
            calls++;
            if (calls == 1) throw Exception('x');
            return 'data';
          },
          builder: (_, d) => Text(d),
        ),
      );
      await t.pump();
      expect(find.text('Retry'), findsOneWidget);
      await t.tap(find.text('Retry'));
      await t.pump();
      await t.pump();
      expect(find.text('data'), findsOneWidget);
      expect(calls, 2);
    });
  }

  test('AppTheme is cached', () {
    expect(identical(AppTheme.light(), AppTheme.light()), isTrue);
  });
}
