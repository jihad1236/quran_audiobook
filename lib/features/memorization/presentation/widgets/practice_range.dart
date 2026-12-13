import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import '../../domain/entities/memorization_entity.dart';

/// Starts the audio player on the range (with per-ayat repeat) and opens it.
void practiceRange(BuildContext context, MemorizationEntity m) {
  final surah = context.surahById(m.surahId);
  if (surah == null) return;
  final audio = context.read<AudioPlayerBloc>();
  audio.add(PlaySurahEvent(surah, startAyatNumber: m.startAyat));
  audio.add(
    ConfigureMemorizationRangeEvent(
      startAyat: m.startAyat,
      endAyat: m.endAyat,
      repeatPerAyat: m.repeatCount,
    ),
  );
  final router = GoRouter.of(context);
  if (router.canPop()) router.pop();
  router.push(RouteNames.player);
}
