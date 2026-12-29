import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/theme/app_theme.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_dashboard.dart';
import 'package:quran_audiobook/features/explore/presentation/widgets/qibla_compass.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('turnTo takes the short way round', () {
    expect(turnTo(10, 350), 20);
    expect(turnTo(350, 10), -20);
    expect(turnTo(278, 278), 0);
  });

  testWidgets('follows the heading and reports alignment', (tester) async {
    final events = StreamController<CompassEvent>();
    addTearDown(events.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: QiblaCompass(
              qibla: const QiblaInfo(
                direction: 278,
                compassBearing: 'W',
                distanceKm: 5000,
              ),
              lat: 23.8,
              lng: 90.4,
              events: events.stream,
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('No compass reading'), findsOneWidget);

    events.add(CompassEvent.fromList([200, 0, 15]));
    await tester.pump();
    await tester.pump();
    expect(find.text('Turn right 78°'), findsOneWidget);

    events.add(CompassEvent.fromList([276, 0, 15]));
    await tester.pump();
    await tester.pump();
    expect(find.text('You are facing the Qibla'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
