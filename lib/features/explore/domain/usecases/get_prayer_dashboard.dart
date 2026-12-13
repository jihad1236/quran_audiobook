import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/prayer_dashboard.dart';
import '../entities/prayer_query.dart';
import '../repositories/prayer_repository.dart';

class GetPrayerDashboard implements UseCase<PrayerDashboard, PrayerQuery> {
  const GetPrayerDashboard(this._repository);

  final PrayerRepository _repository;

  @override
  Future<Either<Failure, PrayerDashboard>> call(PrayerQuery params) =>
      _repository.getDashboard(params);
}
