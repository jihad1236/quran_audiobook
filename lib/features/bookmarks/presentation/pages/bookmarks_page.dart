import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../widgets/bookmark_tab.dart';
import '../widgets/bookmark_tab_chips.dart';
import '../widgets/bookmarks_body.dart';
import '../widgets/bookmarks_header.dart';

/// Saved ayahs, surahs, favorites and notes.
class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  final _tab = ValueNotifier<BookmarkTab>(BookmarkTab.ayahs);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isDark ? AppGradients.night : AppGradients.scaffold,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            child: Column(
              children: [
                const BookmarksHeader(),
                BookmarkTabChips(tab: _tab),
                Expanded(child: BookmarksBody(tab: _tab)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
