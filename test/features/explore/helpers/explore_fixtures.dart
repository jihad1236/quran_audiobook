import 'package:quran_audiobook/features/explore/domain/entities/prayer_dashboard.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_times.dart';
import 'package:quran_audiobook/features/explore/domain/entities/ramadan_timetable.dart';
import 'package:quran_audiobook/features/explore/domain/entities/random_ayah.dart';

final fetchedAt = DateTime.utc(2026, 12, 13, 5, 11);

PrayerTimes fixtureTimes({String? next = 'dhuhr'}) => PrayerTimes(
  times: const {
    'fajr': '05:11',
    'sunrise': '06:32',
    'dhuhr': '11:53',
    'asr': '15:37',
    'maghrib': '17:13',
    'isha': '18:34',
  },
  datetimes: {'dhuhr': DateTime.utc(2026, 12, 13, 5, 53)},
  nextPrayer: next,
  minutesUntilNext: next == null ? null : 41,
  fetchedAt: fetchedAt,
);

PrayerDashboard fixtureDashboard({String? next = 'dhuhr'}) => PrayerDashboard(
  prayerTimes: fixtureTimes(next: next),
  qibla: const QiblaInfo(
    direction: 277.57,
    compassBearing: 'W',
    distanceKm: 5170.84,
  ),
  moon: const MoonInfo(
    phase: 'Waxing Crescent',
    illuminationPct: '18.2',
    ageDays: 4.18,
    nextNewMoon: '2027-01-07',
    nextEventName: "Isra and Mi'raj",
    nextEventHijriDate: '27 Rajab 1448 AH',
  ),
  hijriFormatted: '04 Rajab 1448 AH',
  gregorianFormatted: 'Sunday, December 13, 2026',
);

const fixtureAyah = RandomAyah(
  arabic: 'فَـَٔامَنَ لَهُۥ لُوطٌ',
  translation: 'And Lot believed him.',
  surahName: "Al-'Ankabut",
  verseKey: '29:26',
);

const fixtureRamadan = RamadanTimetable(
  hijriYear: 1448,
  start: '2027-02-08',
  end: '2027-03-08',
  totalDays: 2,
  days: [
    RamadanDay(day: 1, date: '2027-02-08', suhoorEnds: '05:19', iftar: '17:49'),
    RamadanDay(day: 2, date: '2027-02-09', suhoorEnds: '05:19', iftar: '17:50'),
  ],
);
