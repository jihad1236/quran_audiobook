import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/prayer_dashboard.dart';
import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/ramadan_timetable.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../datasources/prayer_remote_datasource.dart';

class PrayerRepositoryImpl implements PrayerRepository {
  const PrayerRepositoryImpl(this._remote);

  final PrayerRemoteDataSource _remote;

  @override
  Future<Either<Failure, PrayerDashboard>> getDashboard(
    PrayerQuery query,
  ) async {
    try {
      return Right(await _remote.fetchDashboard(query));
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, RamadanTimetable>> getRamadan(
    PrayerQuery query,
    int year,
  ) async {
    try {
      return Right(await _remote.fetchRamadan(query, year));
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
