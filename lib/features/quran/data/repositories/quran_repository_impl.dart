import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ayat_entity.dart';
import '../../domain/entities/reciter_entity.dart';
import '../../domain/entities/similar_verse_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/entities/tafsir_entity.dart';
import '../../domain/entities/word_entity.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_local_datasource.dart';
import '../datasources/quran_remote_datasource.dart';

class QuranRepositoryImpl implements QuranRepository {
  const QuranRepositoryImpl({required this.remote, required this.local});

  final QuranRemoteDataSource remote;
  final QuranLocalDataSource local;

  // Text content never fails: remote first, bundled content when offline.
  @override
  Future<Either<Failure, List<SurahEntity>>> getSurahs() async {
    try {
      return Right(await remote.fetchSurahs());
    } catch (_) {
      return Right(local.surahs());
    }
  }

  @override
  Future<Either<Failure, List<AyatEntity>>> getSurahAyats(
    int surahId, {
    String reciterId = '1',
  }) async {
    try {
      return Right(await remote.fetchSurahAyats(surahId, reciterId));
    } catch (_) {
      return Right(local.ayatsForSurah(surahId));
    }
  }

  @override
  Future<Either<Failure, List<ReciterEntity>>> getReciters() async {
    try {
      return Right(await remote.fetchReciters());
    } catch (_) {
      return Right(local.reciters());
    }
  }

  @override
  Future<Either<Failure, List<AyatEntity>>> searchAyats(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const Right([]);
    try {
      return Right(await remote.searchAyats(q));
    } catch (_) {
      return Right(local.searchAyats(q));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAyahAudioUrls(
    int surahId,
    String reciterId,
  ) async {
    try {
      return Right(await remote.fetchAyahAudioUrls(surahId, reciterId));
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Right(await body());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, TafsirEntity>> getTafsir(
    String sourceKey,
    int surahId,
    int ayah,
  ) => _guard(() => remote.fetchTafsir(sourceKey, surahId, ayah));

  @override
  Future<Either<Failure, List<WordEntity>>> getWords(int surahId, int ayah) =>
      _guard(() => remote.fetchWords(surahId, ayah));

  @override
  Future<Either<Failure, List<SimilarVerseEntity>>> getSimilarVerses(
    int surahId,
    int ayah,
  ) => _guard(() => remote.fetchSimilarVerses(surahId, ayah));
}
