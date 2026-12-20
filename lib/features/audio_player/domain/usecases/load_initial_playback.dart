import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/domain/usecases/get_reciters.dart';
import '../../../quran/domain/usecases/get_surah_ayats.dart';
import '../../../quran/domain/usecases/get_surahs.dart';
import '../entities/initial_playback.dart';
import '../repositories/player_preferences_repository.dart';

/// Restores the last reciter / speed / surah / ayah (defaults: first reciter,
/// first surah, ayah 1, speed 1.0) and loads the queue for it.
class LoadInitialPlayback implements UseCase<InitialPlayback, NoParams> {
  const LoadInitialPlayback({
    required this.getReciters,
    required this.getSurahs,
    required this.getSurahAyats,
    required this.preferences,
  });

  final GetReciters getReciters;
  final GetSurahs getSurahs;
  final GetSurahAyats getSurahAyats;
  final PlayerPreferencesRepository preferences;

  @override
  Future<Either<Failure, InitialPlayback>> call(NoParams params) async {
    final prefs = preferences.load();

    final recitersResult = await getReciters(const NoParams());
    final surahsResult = await getSurahs(const NoParams());
    // Copy into exactly-typed lists: the data layer returns List<XModel>, and a
    // covariant list rejects an `orElse` returning another entity at runtime.
    final reciters = List<ReciterEntity>.of(
      recitersResult.getOrElse(() => const <ReciterEntity>[]),
    );
    final surahs = List<SurahEntity>.of(
      surahsResult.getOrElse(() => const <SurahEntity>[]),
    );
    if (reciters.isEmpty || surahs.isEmpty) {
      return Left(
        recitersResult.fold((f) => f, (_) => null) ??
            surahsResult.fold((f) => f, (_) => null) ??
            const UnexpectedFailure(),
      );
    }

    final reciter = reciters.firstWhere(
      (r) => r.id == prefs.reciterId,
      orElse: () => reciters.first,
    );
    final surah = surahs.firstWhere(
      (s) => s.id == prefs.surahId,
      orElse: () => surahs.first,
    );
    final ayatsResult = await getSurahAyats(
      GetSurahAyatsParams(surah.id, reciterId: reciter.id),
    );
    return ayatsResult.map((ayats) {
      final index = ayats.isEmpty
          ? 0
          : (prefs.ayatNumber - 1).clamp(0, ayats.length - 1);
      int? remainingSleepMinutes;
      final sleepEnd = prefs.sleepTimerEndEpochMs;
      if (sleepEnd != null) {
        final remainingMs = sleepEnd - DateTime.now().millisecondsSinceEpoch;
        if (remainingMs > 0) {
          remainingSleepMinutes = (remainingMs / 60000).ceil();
        }
      }
      return InitialPlayback(
        reciters: reciters,
        reciter: reciter,
        surah: surah,
        ayats: ayats,
        ayatIndex: index,
        speed: prefs.speed,
        mode: prefs.mode,
        memStartAyat: prefs.memStartAyat,
        memEndAyat: prefs.memEndAyat,
        memRepeatPerAyat: prefs.memRepeatPerAyat,
        positionSeconds: prefs.positionSeconds,
        sleepTimerMinutes: remainingSleepMinutes,
      );
    });
  }
}
