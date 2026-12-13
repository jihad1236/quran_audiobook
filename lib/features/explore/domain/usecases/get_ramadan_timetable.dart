import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/prayer_query.dart';
import '../entities/ramadan_timetable.dart';
import '../repositories/prayer_repository.dart';

class RamadanParams extends Equatable {
  const RamadanParams(this.query, this.year);

  final PrayerQuery query;
  final int year;

  @override
  List<Object?> get props => [query, year];
}

class GetRamadanTimetable implements UseCase<RamadanTimetable, RamadanParams> {
  const GetRamadanTimetable(this._repository);

  final PrayerRepository _repository;

  @override
  Future<Either<Failure, RamadanTimetable>> call(RamadanParams params) =>
      _repository.getRamadan(params.query, params.year);
}
