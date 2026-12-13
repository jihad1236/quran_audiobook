/// Where downloaded ayah audio lives on the device:
/// `<documents>/quran_audio/<reciterId>/<surah>/<ayah>.mp3`.
/// A `.done` marker file means the whole surah finished downloading.
abstract interface class DownloadsFileDataSource {
  /// False in the browser (no file system).
  bool get isSupported;

  Future<String?> localAyahPath(String reciterId, int surahId, int ayah);

  /// Every completed download on disk: (reciterId, surahId).
  Future<List<(String, int)>> completed();

  Future<int> surahBytes(String reciterId, int surahId);

  Future<bool> hasAyah(String reciterId, int surahId, int ayah);

  /// Temporary path a download of an ayah is written to (creates the folder).
  /// Throws `UnsupportedPlatformException` where files are not available.
  Future<String> partPath(String reciterId, int surahId, int ayah);

  /// Moves the finished temp file of [partPath] to its final place.
  Future<void> commitAyah(String reciterId, int surahId, int ayah);

  Future<void> markDone(String reciterId, int surahId);

  Future<void> deleteSurah(String reciterId, int surahId);
}
