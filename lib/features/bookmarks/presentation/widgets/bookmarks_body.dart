import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/widgets/card_grid_sliver.dart';
import '../../../../core/shared/widgets/empty_state_widget.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../bloc/bookmarks/bookmarks_bloc.dart';
import 'bookmark_ayah_card.dart';
import 'bookmark_tab.dart';
import 'saved_surah_card.dart';

/// Content under the tab chips. Switches list per tab; each list listens only
/// to the slice of state it renders.
class BookmarksBody extends StatelessWidget {
  const BookmarksBody({super.key, required this.tab});

  final ValueNotifier<BookmarkTab> tab;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<BookmarkTab>(
      valueListenable: tab,
      builder: (context, t, _) => t == BookmarkTab.surahs
          ? const _SavedSurahsList()
          : _AyahBookmarksList(tab: t),
    );
  }
}

const _listPadding = EdgeInsets.fromLTRB(20, 0, 20, 24);

class _AyahBookmarksList extends StatelessWidget {
  const _AyahBookmarksList({required this.tab});

  final BookmarkTab tab;

  @override
  Widget build(BuildContext context) {
    final items = context.select<BookmarksBloc, List<BookmarkEntity>>(
      (b) => switch (tab) {
        BookmarkTab.favorites => b.state.favorites,
        BookmarkTab.notes => b.state.withNotes,
        _ => b.state.items,
      },
    );
    if (items.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.bookmark_border_rounded,
        title: 'Nothing here yet',
        subtitle: 'Tap the bookmark icon on any Ayat to save it here.',
      );
    }
    return LayoutBuilder(
      builder: (context, c) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: _listPadding,
            sliver: CardGridSliver(
              itemCount: items.length,
              columns: cardColumnsForWidth(c.maxWidth),
              itemBuilder: (context, i) =>
                  BookmarkAyahCard(key: ValueKey(items[i].id), item: items[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedSurahsList extends StatelessWidget {
  const _SavedSurahsList();

  @override
  Widget build(BuildContext context) {
    final ids = context.select<QuranLibraryBloc, Set<int>>(
      (b) => b.state.favoriteSurahIds,
    );
    if (ids.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.menu_book_rounded,
        title: 'No saved Surahs',
        subtitle: 'Add a Surah to favorites from the Quran tab.',
      );
    }
    final list = ids.toList(growable: false);
    return LayoutBuilder(
      builder: (context, c) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: _listPadding,
            sliver: CardGridSliver(
              itemCount: list.length,
              columns: cardColumnsForWidth(c.maxWidth),
              itemBuilder: (context, i) =>
                  SavedSurahCard(key: ValueKey(list[i]), surahId: list[i]),
            ),
          ),
        ],
      ),
    );
  }
}
