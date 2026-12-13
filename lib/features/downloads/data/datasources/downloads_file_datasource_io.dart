import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'downloads_file_datasource.dart';

/// dart:io implementation (Android, iOS, macOS, desktop).
class IoDownloadsFileDataSource implements DownloadsFileDataSource {
  Directory? _root;

  @override
  bool get isSupported => true;

  Future<Directory> _rootDir() async {
    final cached = _root;
    if (cached != null) return cached;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/quran_audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    return _root = dir;
  }

  Future<Directory> _surahDir(String reciterId, int surah) async =>
      Directory('${(await _rootDir()).path}/$reciterId/$surah');

  Future<File> _ayahFile(String reciterId, int surah, int ayah) async =>
      File('${(await _surahDir(reciterId, surah)).path}/$ayah.mp3');

  @override
  Future<String?> localAyahPath(String reciterId, int surahId, int ayah) async {
    final f = await _ayahFile(reciterId, surahId, ayah);
    return await f.exists() ? f.path : null;
  }

  @override
  Future<bool> hasAyah(String reciterId, int surahId, int ayah) async =>
      (await _ayahFile(reciterId, surahId, ayah)).exists();

  @override
  Future<String> partPath(String reciterId, int surahId, int ayah) async {
    await (await _surahDir(reciterId, surahId)).create(recursive: true);
    return '${(await _ayahFile(reciterId, surahId, ayah)).path}.part';
  }

  @override
  Future<void> commitAyah(String reciterId, int surahId, int ayah) async {
    final target = await _ayahFile(reciterId, surahId, ayah);
    await File('${target.path}.part').rename(target.path);
  }

  @override
  Future<void> markDone(String reciterId, int surahId) async {
    final dir = await _surahDir(reciterId, surahId);
    await File('${dir.path}/.done').writeAsString('ok');
  }

  @override
  Future<int> surahBytes(String reciterId, int surahId) async {
    final d = await _surahDir(reciterId, surahId);
    if (!await d.exists()) return 0;
    var total = 0;
    await for (final e in d.list()) {
      if (e is File && e.path.endsWith('.mp3')) total += await e.length();
    }
    return total;
  }

  @override
  Future<void> deleteSurah(String reciterId, int surahId) async {
    final d = await _surahDir(reciterId, surahId);
    if (await d.exists()) await d.delete(recursive: true);
  }

  @override
  Future<List<(String, int)>> completed() async {
    final r = await _rootDir();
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
