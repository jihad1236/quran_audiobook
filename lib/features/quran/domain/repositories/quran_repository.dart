import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/ayat_entity.dart';
import '../entities/reciter_entity.dart';
import '../entities/similar_verse_entity.dart';
import '../entities/surah_entity.dart';
import '../entities/tafsir_entity.dart';
import '../entities/word_entity.dart';

/// Quran text, reciters and audio URLs. Implementations fall back to bundled
/// content when offline, so text queries rarely fail.
abstract interface class QuranRepository {
  Future<Either<Failure, List<SurahEntity>>> getSurahs();

  Future<Either<Failure, List<AyatEntity>>> getSurahAyats(
    int surahId, {
    String reciterId = '1',
  });

  Future<Either<Failure, List<ReciterEntity>>> getReciters();

  Future<Either<Failure, List<AyatEntity>>> searchAyats(String query);

  /// Ayah-by-ayah audio URLs for a Surah + reciter (needed for downloads).
  Future<Either<Failure, List<String>>> getAyahAudioUrls(
    int surahId,
    String reciterId,
  );

  Future<Either<Failure, TafsirEntity>> getTafsir(
    String sourceKey,
    int surahId,
    int ayah,
  );

  Future<Either<Failure, List<WordEntity>>> getWords(int surahId, int ayah);

  Future<Either<Failure, List<SimilarVerseEntity>>> getSimilarVerses(
    int surahId,
    int ayah,
  );
}
