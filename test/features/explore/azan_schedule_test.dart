import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/app/reminders/azan_service.dart';

void main() {
  test('keeps only future, selected prayers', () {
    final alarms = AzanService.alarmsFrom(
      {
        'days': [
          {
            'prayer_datetimes': {
              'fajr': '2027-01-01T05:20:00+06:00',
              'sunrise': '2027-01-01T06:41:00+06:00',
              'dhuhr': '2027-01-01T12:03:00+06:00',
              'asr': '2027-01-01T15:47:00+06:00',
            },
          },
        ],
      },
      {'fajr', 'asr'},
      DateTime.parse('2027-01-01T06:00:00+06:00'),
    );

    expect(alarms, [
      {
        'prayer': 'asr',
        'at': DateTime.parse('2027-01-01T15:47:00+06:00')
            .millisecondsSinceEpoch,
      },
    ]);
  });
}
