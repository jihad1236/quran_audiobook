import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../quran/domain/usecases/get_ayah_audio_urls.dart';
import '../../../quran/domain/usecases/get_surah_ayats.dart';
import '../../domain/entities/download_item_entity.dart';
import '../../domain/entities/download_progress_entity.dart';
import '../../domain/repositories/downloads_repository.dart';
import '../datasources/downloads_file_datasource.dart';

class DownloadsRepositoryImpl implements DownloadsRepository {
  DownloadsRepositoryImpl({
    required this._files,
    required this._dio,
    required GetAyahAudioUrls getAyahAudioUrls,
    this._getSurahAyats,
  }) : _getUrls = getAyahAudioUrls;

  final DownloadsFileDataSource _files;
  final DioClient _dio;
  final GetAyahAudioUrls _getUrls;
  final GetSurahAyats? _getSurahAyats;
  final Map<String, CancelToken> _tokens = {};

  static const _retryMessage = 'Download failed. Tap resume to retry.';

  static double _mb(int bytes) =>
      double.parse((bytes / (1024 * 1024)).toStringAsFixed(1));

  @override
  Future<Either<Failure, String?>> localAyahPath(
    String reciterId,
    int surahId,
    int ayatNumber,
  ) async {
    try {
      return Right(await _files.localAyahPath(reciterId, surahId, ayatNumber));
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<DownloadItemEntity>>>
  getCompletedDownloads() async {
    try {
      final items = <DownloadItemEntity>[];
      for (final (rid, sid) in await _files.completed()) {
        final bytes = await _files.surahBytes(rid, sid);
        items.add(
          DownloadItemEntity(
            id: downloadId(sid, rid),
            surahId: sid,
            surahName: 'Surah $sid',
            reciterId: rid,
            reciterName: 'Reciter $rid',
            totalMb: _mb(bytes),
            progress: 1,
            status: DownloadStatus.completed,
          ),
        );
      }
      return Right(items);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Stream<Either<Failure, DownloadProgressEntity>> downloadSurah(
    String reciterId,
    int surahId,
  ) async* {
    if (!_files.isSupported) {
      yield const Left(UnsupportedFailure(downloadsUnsupportedMessage));
      return;
    }
    final id = downloadId(surahId, reciterId);
    final token = CancelToken();
    _tokens[id]?.cancel('replaced');
    _tokens[id] = token;
    try {
      // Cache the Surah's Ayat text (Arabic/English/Bangla) into local storage
      // alongside the audio MP3s so downloaded Surahs work 100% offline.
      if (_getSurahAyats != null) {
        try {
          await _getSurahAyats(
            GetSurahAyatsParams(surahId, reciterId: reciterId),
          );
        } catch (_) {}
      }
      final urls = (await _getUrls(GetAyahAudioUrlsParams(surahId, reciterId)))
          .fold((f) => throw f, (u) => u);
      for (var i = 0; i < urls.length; i++) {
        if (token.isCancelled) return;
        final ayah = i + 1;
        if (!await _files.hasAyah(reciterId, surahId, ayah)) {
          final part = await _files.partPath(reciterId, surahId, ayah);
          await _dio.downloadFile(urls[i], part, cancelToken: token);
          await _files.commitAyah(reciterId, surahId, ayah);
        }
        yield Right(DownloadProgressEntity((i + 1) / urls.length));
      }
      await _files.markDone(reciterId, surahId);
      final bytes = await _files.surahBytes(reciterId, surahId);
      yield Right(DownloadProgressEntity(1, totalBytes: bytes));
    } catch (e) {
      if (token.isCancelled) return;
      yield Left(_downloadFailure(e));
    } finally {
      if (identical(_tokens[id], token)) _tokens.remove(id);
    }
  }

  Failure _downloadFailure(Object e) {
    if (e is Failure) return e;
    if (e is ServerException) return ServerFailure(e.message);
    if (e is UnsupportedPlatformException) {
      return UnsupportedFailure(e.message);
    }
    return const UnexpectedFailure(_retryMessage);
  }

  @override
  Future<Either<Failure, Unit>> cancelDownload(
    String reciterId,
    int surahId,
  ) async {
    _tokens.remove(downloadId(surahId, reciterId))?.cancel('cancelled');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteDownload(
    String reciterId,
    int surahId,
  ) async {
    try {
      _tokens.remove(downloadId(surahId, reciterId))?.cancel('deleted');
      await _files.deleteSurah(reciterId, surahId);
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
