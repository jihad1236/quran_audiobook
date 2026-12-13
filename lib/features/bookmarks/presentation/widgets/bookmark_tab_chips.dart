import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/widgets/choice_chip_row.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../bloc/bookmarks/bookmarks_bloc.dart';
import 'bookmark_tab.dart';

typedef _Counts = ({int ayahs, int surahs, int favorites, int notes});

class BookmarkTabChips extends StatelessWidget {
  const BookmarkTabChips({super.key, required this.tab});

  final ValueNotifier<BookmarkTab> tab;

  @override
  Widget build(BuildContext context) {
    final ayahs = context.select<BookmarksBloc, int>(
      (b) => b.state.items.length,
    );
    final favorites = context.select<BookmarksBloc, int>(
      (b) => b.state.favorites.length,
    );
    final notes = context.select<BookmarksBloc, int>(
      (b) => b.state.withNotes.length,
    );
    final surahs = context.select<QuranLibraryBloc, int>(
      (b) => b.state.favoriteSurahIds.length,
    );
    final counts = (
      ayahs: ayahs,
      surahs: surahs,
      favorites: favorites,
      notes: notes,
    );
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 14),
      child: ValueListenableBuilder<BookmarkTab>(
        valueListenable: tab,
        builder: (context, selected, _) => ChoiceChipRow<BookmarkTab>(
          values: BookmarkTab.values,
          selected: selected,
          labelOf: (t) => '${t.label} (${_countOf(counts, t)})',
          iconOf: (t) => t.icon,
          onSelected: (t) => tab.value = t,
        ),
      ),
    );
  }

  static int _countOf(_Counts c, BookmarkTab t) => switch (t) {
    BookmarkTab.ayahs => c.ayahs,
    BookmarkTab.surahs => c.surahs,
    BookmarkTab.favorites => c.favorites,
    BookmarkTab.notes => c.notes,
  };
}
