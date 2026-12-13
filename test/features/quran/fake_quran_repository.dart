import 'package:dartz/dartz.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/reciter_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/similar_verse_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/tafsir_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/word_entity.dart';
import 'package:quran_audiobook/features/quran/domain/repositories/quran_repository.dart';

/// Offline repository backed by bundled data, for hermetic widget tests.
class FakeQuranRepository implements QuranRepository {
  static const _local = QuranLocalDataSourceImpl();

  @override
  Future<Either<Failure, List<SurahEntity>>> getSurahs() async =>
      Right(List<SurahEntity>.of(_local.surahs()));

  @override
  Future<Either<Failure, List<AyatEntity>>> getSurahAyats(
    int surahId, {
    String reciterId = '1',
  }) async => Right(List<AyatEntity>.of(_local.ayatsForSurah(surahId)));

  @override
  Future<Either<Failure, List<ReciterEntity>>> getReciters() async =>
      Right(List<ReciterEntity>.of(_local.reciters()));

  @override
  Future<Either<Failure, List<AyatEntity>>> searchAyats(String query) async =>
      Right(List<AyatEntity>.of(_local.searchAyats(query)));

  @override
  Future<Either<Failure, List<String>>> getAyahAudioUrls(
    int surahId,
    String reciterId,
  ) async => const Right([]);

  @override
  Future<Either<Failure, TafsirEntity>> getTafsir(
    String sourceKey,
    int surahId,
    int ayah,
  ) async => Right(TafsirEntity(sourceKey: sourceKey, text: 'tafsir'));

  @override
  Future<Either<Failure, List<WordEntity>>> getWords(
    int surahId,
    int ayah,
  ) async => const Right([]);

  @override
  Future<Either<Failure, List<SimilarVerseEntity>>> getSimilarVerses(
    int surahId,
    int ayah,
  ) async => const Right([]);
}
