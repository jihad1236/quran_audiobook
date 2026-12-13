import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/surah_entity.dart';
import 'quran_library/quran_library_bloc.dart';

/// Public cross-feature contract: resolve a surah by number without touching
/// the data layer. Use `context.watch` only where the UI must react to the
/// list reloading; `surahById` itself reads once.
extension SurahLookup on BuildContext {
  SurahEntity? surahById(int id) =>
      read<QuranLibraryBloc>().state.surahById(id);
}
