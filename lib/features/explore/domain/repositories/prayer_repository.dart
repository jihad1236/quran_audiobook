import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/prayer_dashboard.dart';
import '../entities/prayer_query.dart';
import '../entities/ramadan_timetable.dart';

abstract interface class PrayerRepository {
  Future<Either<Failure, PrayerDashboard>> getDashboard(PrayerQuery query);

  Future<Either<Failure, RamadanTimetable>> getRamadan(
    PrayerQuery query,
    int year,
  );
}
