import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_times.dart';

import '../helpers/explore_fixtures.dart';

void main() {
  group('PrayerTimes.nextPrayerAt / remainingAt', () {
    test('uses the absolute instant of the next prayer', () {
      final t = fixtureTimes();
      expect(t.nextPrayerAt, DateTime.utc(2026, 12, 13, 5, 53));
      expect(
        t.remainingAt(DateTime.utc(2026, 12, 13, 5, 11, 30)),
        const Duration(minutes: 41, seconds: 30),
      );
    });

    test('rolls over to tomorrow when today instant already passed', () {
      final t = PrayerTimes(
        times: const {'fajr': '05:11'},
        datetimes: {'fajr': DateTime.utc(2026, 12, 13, 5, 11)},
        nextPrayer: 'fajr',
        fetchedAt: DateTime.utc(2026, 12, 13, 19),
      );
      expect(t.nextPrayerAt, DateTime.utc(2026, 12, 14, 5, 11));
    });

    test('falls back to the server minute count', () {
      final t = PrayerTimes(
        times: const {},
        nextPrayer: 'asr',
        minutesUntilNext: 10,
        fetchedAt: fetchedAt,
      );
      expect(t.remainingAt(fetchedAt), const Duration(minutes: 10));
    });

    test('never negative and zero without status', () {
      expect(fixtureTimes().remainingAt(DateTime.utc(2027)), Duration.zero);
      final none = fixtureTimes(next: null);
      expect(none.hasStatus, isFalse);
      expect(none.nextPrayerAt, isNull);
      expect(none.remainingAt(fetchedAt), Duration.zero);
    });
  });

  test('formatCountdown', () {
    expect(PrayerTimes.formatCountdown(Duration.zero), 'now');
    expect(PrayerTimes.formatCountdown(const Duration(seconds: 9)), '9s');
    expect(
      PrayerTimes.formatCountdown(const Duration(minutes: 41, seconds: 5)),
      '41m 05s',
    );
    expect(
      PrayerTimes.formatCountdown(
        const Duration(hours: 2, minutes: 5, seconds: 9),
      ),
      '2h 05m 09s',
    );
  });

  test('displayName', () {
    expect(PrayerTimes.displayName('maghrib'), 'Maghrib');
    expect(PrayerTimes.displayName(null), '');
  });
}
