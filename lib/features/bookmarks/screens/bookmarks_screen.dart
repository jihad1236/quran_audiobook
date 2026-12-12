import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/choice_chip_row.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/bookmark_model.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../audio_player/screens/audio_player_screen.dart';
import '../../quran/bloc/quran_library_bloc.dart';
import '../../search/screens/search_screen.dart';
import '../../surah/screens/surah_reader_screen.dart';
import '../bloc/bookmarks_bloc.dart';

enum _BookmarkTab { ayahs, surahs, favorites, notes }

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  _BookmarkTab _tab = _BookmarkTab.ayahs;

  static String _time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '${h.toString().padLeft(2, '0')}:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<BookmarksBloc, BookmarksState>(
          builder: (context, state) {
            final favSurahs = context.select<QuranLibraryBloc, List<int>>(
              (b) => b.state.favoriteSurahIds.toList(),
            );
            final fav = state.items
                .where((e) => e.collectionName == 'Favorites')
                .toList();
            final notes = state.items.where((e) => e.note.isNotEmpty).toList();
            final counts = {
              _BookmarkTab.ayahs: state.items.length,
              _BookmarkTab.surahs: favSurahs.length,
              _BookmarkTab.favorites: fav.length,
              _BookmarkTab.notes: notes.length,
            };
            final items = switch (_tab) {
              _BookmarkTab.ayahs => state.items,
              _BookmarkTab.favorites => fav,
              _BookmarkTab.notes => notes,
              _BookmarkTab.surahs => const <BookmarkModel>[],
            };
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bookmarks',
                              style: QuranAppTextStyles.headingLarge(context)
                                  .copyWith(fontSize: 28),
                            ),
                            Text(
                              'Your saved Ayahs & Surahs',
                              style: QuranAppTextStyles.caption(context)
                                  .copyWith(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Theme.of(context).colorScheme.surface,
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: IconButton(
                          icon: const Icon(Icons.search_rounded, size: 26),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SearchScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 12),
                  child: ChoiceChipRow<_BookmarkTab>(
                    values: _BookmarkTab.values,
                    selected: _tab,
                    labelOf: (t) =>
                        '${const {_BookmarkTab.ayahs: 'Ayahs', _BookmarkTab.surahs: 'Surahs', _BookmarkTab.favorites: 'Favorites', _BookmarkTab.notes: 'Notes'}[t]} (${counts[t]})',
                    iconOf: (t) => const {
                      _BookmarkTab.ayahs: Icons.bookmark_rounded,
                      _BookmarkTab.surahs: Icons.menu_book_rounded,
                      _BookmarkTab.favorites: Icons.favorite_rounded,
                      _BookmarkTab.notes: Icons.sticky_note_2_rounded,
                    }[t],
                    onSelected: (t) => setState(() => _tab = t),
                  ),
                ),
                Expanded(child: _body(context, items, favSurahs)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    List<BookmarkModel> items,
    List<int> favSurahs,
  ) {
    if (_tab == _BookmarkTab.surahs) {
      if (favSurahs.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.menu_book_rounded,
          title: 'No saved Surahs',
          subtitle: 'Add a Surah to favorites from the Quran tab.',
        );
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          for (final id in favSurahs)
            Builder(
              builder: (context) {
                final s = QuranDummyData.surahs.firstWhere((x) => x.id == id);
                return _CardShell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SurahReaderScreen(surah: s),
                    ),
                  ),
                  leading: Text(
                    '${s.id}',
                    style: const TextStyle(
                      color: QuranAppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.nameArabic,
                        textDirection: TextDirection.rtl,
                        style: QuranAppTextStyles.arabicQuran(
                          fontSize: 24,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${s.nameEnglish} • ${s.totalAyat} Ayat',
                        style: QuranAppTextStyles.body(context),
                      ),
                    ],
                  ),
                  trailing: _PlayPill(
                    onTap: () {
                      context.read<AudioPlayerBloc>().add(PlaySurahEvent(s));
                      openAudioPlayer(context);
                    },
                  ),
                );
              },
            ),
        ],
      );
    }
    if (items.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.bookmark_border_rounded,
        title: 'Nothing here yet',
        subtitle: 'Tap the bookmark icon on any Ayat to save it here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = items[i];
        final surah = QuranDummyData.surahs.firstWhere(
          (s) => s.id == item.surahId,
        );
        return Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) =>
              context.read<BookmarksBloc>().add(RemoveBookmarkEvent(item.id)),
          child: _CardShell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SurahReaderScreen(surah: surah),
              ),
            ),
            leading: const Icon(
              Icons.menu_book_outlined,
              color: QuranAppColors.primary,
              size: 28,
            ),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bookmark_rounded,
                      color: QuranAppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _fmt(item.createdAt),
                      style: QuranAppTextStyles.body(context)
                          .copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: QuranAppColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _time(item.createdAt),
                      style: QuranAppTextStyles.body(context)
                          .copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _PlayPill(
                  onTap: () {
                    context.read<AudioPlayerBloc>().add(
                      PlayAyatEvent(surah, item.ayatNumber),
                    );
                    openAudioPlayer(context);
                  },
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: QuranAppColors.mint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.surahName} • Ayat ${item.ayatNumber}',
                    style: const TextStyle(
                      color: QuranAppColors.primaryDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.arabicSnippet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  style: QuranAppTextStyles.arabicQuran(
                    fontSize: 22,
                    color: Theme.of(context).colorScheme.onSurface,
                  ).copyWith(height: 1.6),
                ),
                Text(
                  item.translationSnippet,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QuranAppTextStyles.body(context)
                      .copyWith(fontSize: 14),
                ),
                if (item.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Note: ${item.note}',
                      style: QuranAppTextStyles.caption(context)
                          .copyWith(color: QuranAppColors.primary),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _fmt(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${m[d.month - 1]}, ${d.year}';
  }
}

class _PlayPill extends StatelessWidget {
  const _PlayPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: QuranAppColors.mint,
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.play_arrow_rounded,
              color: QuranAppColors.primaryDark,
              size: 22,
            ),
            SizedBox(width: 4),
            Text(
              'Play',
              style: TextStyle(
                color: QuranAppColors.primaryDark,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// White card with a green accent edge and a mint icon bubble.
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.leading,
    required this.child,
    required this.trailing,
    this.onTap,
  });

  final Widget leading;
  final Widget child;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: const Border(
          left: BorderSide(color: QuranAppColors.primary, width: 3),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: QuranAppColors.primary.withValues(alpha: 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                margin: const EdgeInsets.only(top: 16),
                decoration: const BoxDecoration(
                  color: QuranAppColors.mint,
                  shape: BoxShape.circle,
                ),
                child: leading,
              ),
              const SizedBox(width: 12),
              Expanded(child: child),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
