import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/bootstrap/app_bootstrap.dart';
import 'app/di/injection_container.dart';
import 'features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'features/audio_player/presentation/notification/quran_audio_handler.dart';

Future<void> main() async {
  await bootstrap();
  await QuranAudioHandler.start(sl<AudioPlayerBloc>());
  runApp(const App());
}
