import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/exceptions.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/explore/data/datasources/prayer_remote_datasource.dart';
import 'package:quran_audiobook/features/explore/data/models/prayer_models.dart';
import 'package:quran_audiobook/features/explore/data/repositories/prayer_repository_impl.dart';
import 'package:quran_audiobook/features/explore/domain/entities/prayer_query.dart';

import '../helpers/explore_fixtures.dart';

class _MockRemote extends Mock implements PrayerRemoteDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(PrayerQuery.initial));
  test('PrayerTimesModel.fromJson parses schedule and status', () {
    final m = PrayerTimesModel.fromJson({
      'prayer_times': {'fajr': '05:11', 'dhuhr': '11:53'},
      'prayer_datetimes': {'dhuhr': '2026-12-13T11:53:00+06:00'},
      'current_status': {'next_prayer': 'dhuhr', 'minutes_until_next': 41},
    }, fetchedAt: fetchedAt);
    expect(m.times['fajr'], '05:11');
    expect(m.nextPrayer, 'dhuhr');
    expect(m.datetimes['dhuhr'], DateTime.utc(2026, 12, 13, 5, 53));
    expect(m.minutesUntilNext, 41);
  });

  test('RamadanTimetableModel.fromJson', () {
    final t = RamadanTimetableModel.fromJson({
      'hijri_year': 1448,
      'ramadan_start': '2027-02-08',
      'ramadan_end': '2027-03-08',
      'total_days': 29,
      'days': [
        {
          'day': 1,
          'date': '2027-02-08',
          'suhoor_ends': '05:19',
          'iftar': '17:49',
        },
      ],
    });
    expect(t.days.single.iftar, '17:49');
    expect(t.totalDays, 29);
  });

  group('PrayerRepositoryImpl', () {
    late _MockRemote remote;
    late PrayerRepositoryImpl repo;
    setUp(() {
      remote = _MockRemote();
      repo = PrayerRepositoryImpl(remote);
    });

    test('returns Right on success', () async {
      final d = fixtureDashboard();
      when(() => remote.fetchDashboard(any())).thenAnswer(
        (_) async => PrayerDashboardModel(
          prayerTimes: d.prayerTimes,
          qibla: d.qibla,
          moon: d.moon,
          hijriFormatted: d.hijriFormatted,
          gregorianFormatted: d.gregorianFormatted,
        ),
      );
      final r = await repo.getDashboard(PrayerQuery.initial);
      expect(r.isRight(), isTrue);
    });

    test('maps exceptions to Failure', () async {
      when(() => remote.fetchDashboard(any()))
          .thenThrow(const NetworkException());
      expect(
        await repo.getDashboard(PrayerQuery.initial),
        const Left<Failure, Never>(NetworkFailure()),
      );
      when(() => remote.fetchRamadan(any(), any())).thenThrow(StateError('x'));
      expect(
        await repo.getRamadan(PrayerQuery.initial, 2027),
        const Left<Failure, Never>(UnexpectedFailure()),
      );
    });
  });
}
