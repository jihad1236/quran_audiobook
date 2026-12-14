import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../bloc/bookmarks/bookmarks_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Title, saved counts and the search button. Rebuilds only when a count
/// changes.
class BookmarksHeader extends StatelessWidget {
  const BookmarksHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bookmarks',
                  style: AppTextStyles.headingLarge(context)
                      .copyWith(fontSize: 32, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                const _SavedCounts(),
              ],
            ),
          ),
          const _SearchButton(),
        ],
      ),
    );
  }
}

class _SavedCounts extends StatelessWidget {
  const _SavedCounts();

  @override
  Widget build(BuildContext context) {
    final ayahs = context.select<BookmarksBloc, int>(
      (b) => b.state.items.length,
    );
    final surahs = context.select<QuranLibraryBloc, int>(
      (b) => b.state.favoriteSurahIds.length,
    );
    return Text(
      '$ayahs saved ayahs · $surahs saved surahs',
      style: AppTextStyles.caption(context).copyWith(fontSize: 14),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton();

  static final _shadow = AppColors.primary.withValues(alpha: 0.35);

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: _shadow,
      child: Ink(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(gradient: AppGradients.brand),
        child: InkWell(
          onTap: () => context.push(RouteNames.search),
          child: const AppIcon(AppIcons.search, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}
