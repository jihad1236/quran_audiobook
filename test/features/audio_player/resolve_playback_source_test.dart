import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/audio_player/domain/entities/playback_source.dart';
import 'package:quran_audiobook/features/audio_player/domain/usecases/resolve_playback_source.dart';
import 'package:quran_audiobook/features/downloads/domain/usecases/get_local_ayah_path.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';

class MockLocalPath extends Mock implements GetLocalAyahPath {}

AyatEntity _ayat(String url) => AyatEntity(
  id: 1,
  surahId: 2,
  ayatNumber: 3,
  arabicText: 'a',
  transliteration: 't',
  englishTranslation: 'e',
  banglaTranslation: 'b',
  audioUrl: url,
);

void main() {
  late MockLocalPath local;
  late ResolvePlaybackSource useCase;

  setUpAll(
    () => registerFallbackValue(
      const LocalAyahPathParams(reciterId: '1', surahId: 1, ayatNumber: 1),
    ),
  );
  setUp(() {
    local = MockLocalPath();
    useCase = ResolvePlaybackSource(local);
  });

  Future<Either<Failure, PlaybackSource>> run(String url) =>
      useCase(ResolvePlaybackSourceParams(reciterId: '9', ayat: _ayat(url)));

  test('prefers the downloaded file', () async {
    when(() => local(any())).thenAnswer((_) async => const Right('/f.mp3'));
    expect(
      await run('http://x'),
      const Right(PlaybackSource.localFile('/f.mp3')),
    );
    verify(
      () => local(
        const LocalAyahPathParams(reciterId: '9', surahId: 2, ayatNumber: 3),
      ),
    );
  });

  test('streams when nothing is downloaded or the lookup fails', () async {
    when(() => local(any())).thenAnswer((_) async => const Right(null));
    expect(
      await run('http://x'),
      const Right(PlaybackSource.remote('http://x')),
    );
    when(() => local(any()))
        .thenAnswer((_) async => const Left(CacheFailure()));
    expect(
      await run('http://x'),
      const Right(PlaybackSource.remote('http://x')),
    );
  });

  test('fails when there is neither file nor url', () async {
    when(() => local(any())).thenAnswer((_) async => const Right(null));
    final r = await run('');
    expect(r.isLeft(), true);
  });
}
