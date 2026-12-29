import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'package:quran_audiobook/features/audio_player/presentation/notification/quran_audio_handler.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';

class _Player extends MockBloc<AudioPlayerEvent, AudioPlayerState>
    implements AudioPlayerBloc {}

const _listening = AudioPlayerState(
  isActive: true,
  isPlaying: true,
  currentSurah: SurahEntity(
    id: 1,
    nameArabic: 'ا',
    nameEnglish: 'Al-Fatihah',
    nameBangla: 'ফা',
    revelationType: RevelationType.makki,
    totalAyat: 7,
  ),
  ayats: [
    AyatEntity(
      id: 1,
      surahId: 1,
      ayatNumber: 1,
      arabicText: 'a',
      transliteration: 't',
      englishTranslation: 'e',
      banglaTranslation: 'b',
    ),
  ],
);

void main() {
  test('mirrors the player and forwards the buttons', () async {
    final player = _Player();
    final states = StreamController<AudioPlayerState>();
    whenListen(player, states.stream, initialState: const AudioPlayerState());
    final handler = QuranAudioHandler(player);
    expect(
      handler.playbackState.value.processingState,
      AudioProcessingState.idle,
    );

    states.add(_listening);
    await Future<void>.delayed(Duration.zero);
    expect(handler.mediaItem.value?.title, 'Al-Fatihah · Ayah 1');
    expect(handler.playbackState.value.playing, true);
    expect(handler.playbackState.value.controls, contains(MediaControl.pause));

    await handler.skipToNext();
    await handler.stop();
    verify(() => player.add(const NextAyatEvent())).called(1);
    verify(() => player.add(const DismissPlayerEvent())).called(1);

    states.add(_listening.copyWith(isActive: false, isPlaying: false));
    await Future<void>.delayed(Duration.zero);
    expect(
      handler.playbackState.value.processingState,
      AudioProcessingState.idle,
    );

    await handler.dispose();
    await states.close();
  });
}
