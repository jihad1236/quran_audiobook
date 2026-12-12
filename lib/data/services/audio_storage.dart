import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where downloaded ayah audio lives:
/// `<documents>/quran_audio/<reciterId>/<surah>/<ayah>.mp3`
/// A `.done` marker file means the whole Surah finished downloading.
class AudioStorage {
  AudioStorage._();
  static final AudioStorage instance = AudioStorage._();

  Directory? _root;

  Future<Directory> root() async {
    if (_root != null) return _root!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/quran_audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    return _root = dir;
  }

  Future<Directory> surahDir(String reciterId, int surah) async {
    final r = await root();
    return Directory('${r.path}/$reciterId/$surah');
  }

  Future<File> ayahFile(String reciterId, int surah, int ayah) async =>
      File('${(await surahDir(reciterId, surah)).path}/$ayah.mp3');

  /// Local path of an ayah if it has been downloaded, otherwise null.
  Future<String?> localAyahPath(String reciterId, int surah, int ayah) async {
    final f = await ayahFile(reciterId, surah, ayah);
    return await f.exists() ? f.path : null;
  }

  Future<File> doneMarker(String reciterId, int surah) async =>
      File('${(await surahDir(reciterId, surah)).path}/.done');

  Future<int> surahBytes(String reciterId, int surah) async {
    final d = await surahDir(reciterId, surah);
    if (!await d.exists()) return 0;
    var total = 0;
    await for (final e in d.list()) {
      if (e is File && e.path.endsWith('.mp3')) total += await e.length();
    }
    return total;
  }

  Future<void> deleteSurah(String reciterId, int surah) async {
    final d = await surahDir(reciterId, surah);
    if (await d.exists()) await d.delete(recursive: true);
  }

  /// Every completed download on disk: (reciterId, surah).
  Future<List<(String, int)>> completed() async {
    final r = await root();
    final out = <(String, int)>[];
    await for (final rec in r.list()) {
      if (rec is! Directory) continue;
      final rid = rec.path.split(Platform.pathSeparator).last;
      await for (final s in rec.list()) {
        if (s is! Directory) continue;
        final n = int.tryParse(s.path.split(Platform.pathSeparator).last);
        if (n != null && await File('${s.path}/.done').exists()) {
          out.add((rid, n));
        }
      }
    }
    return out;
  }
}
