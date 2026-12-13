import '../../../../core/error/exceptions.dart';
import '../../domain/repositories/downloads_repository.dart';
import 'downloads_file_datasource.dart';

/// Browser build: there is no file system, so nothing is ever stored.
class UnsupportedDownloadsFileDataSource implements DownloadsFileDataSource {
  const UnsupportedDownloadsFileDataSource();

  @override
  bool get isSupported => false;

  @override
  Future<String?> localAyahPath(
    String reciterId,
    int surahId,
    int ayah,
  ) async => null;

  @override
  Future<List<(String, int)>> completed() async => const [];

  @override
  Future<int> surahBytes(String reciterId, int surahId) async => 0;

  @override
  Future<bool> hasAyah(String reciterId, int surahId, int ayah) async => false;

  @override
  Future<String> partPath(String reciterId, int surahId, int ayah) =>
      throw const UnsupportedPlatformException(downloadsUnsupportedMessage);

  @override
  Future<void> commitAyah(String reciterId, int surahId, int ayah) =>
      throw const UnsupportedPlatformException(downloadsUnsupportedMessage);

  @override
  Future<void> markDone(String reciterId, int surahId) =>
      throw const UnsupportedPlatformException(downloadsUnsupportedMessage);

  @override
  Future<void> deleteSurah(String reciterId, int surahId) async {}
}
