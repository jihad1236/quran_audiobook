import 'package:equatable/equatable.dart';

import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';

/// Everything the player needs to show a track before anything is played.
class InitialPlayback extends Equatable {
  const InitialPlayback({
    required this.reciters,
    required this.reciter,
    required this.surah,
    required this.ayats,
    required this.ayatIndex,
    required this.speed,
  });

  final List<ReciterEntity> reciters;
  final ReciterEntity reciter;
  final SurahEntity surah;
  final List<AyatEntity> ayats;
  final int ayatIndex;
  final double speed;

  @override
  List<Object?> get props => [
    reciters,
    reciter,
    surah,
    ayats,
    ayatIndex,
    speed,
  ];
}
