import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/usecases/get_surah_ayats.dart';

/// The "Daily Ayah" shown on Home: the 5th ayah of Al-Fatihah.
class GetDailyAyah implements UseCase<AyatEntity, NoParams> {
  const GetDailyAyah(this._getSurahAyats);

  static const int surahId = 1;
  static const int ayahIndex = 4;

  final GetSurahAyats _getSurahAyats;

  @override
  Future<Either<Failure, AyatEntity>> call(NoParams params) async {
    final result = await _getSurahAyats(const GetSurahAyatsParams(surahId));
    return result.fold(Left.new, (ayats) {
      if (ayats.isEmpty) return const Left(CacheFailure('No ayat available'));
      return Right(ayats[ayahIndex < ayats.length ? ayahIndex : 0]);
    });
  }
}
