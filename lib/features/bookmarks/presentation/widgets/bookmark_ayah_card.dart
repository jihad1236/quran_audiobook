import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../bloc/bookmarks/bookmarks_bloc.dart';
import 'play_pill.dart';

/// Swipe-to-delete bookmark card.
class BookmarkAyahCard extends StatelessWidget {
  const BookmarkAyahCard({super.key, required this.item});

  final BookmarkEntity item;

  static final _dismissBackground = BoxDecoration(
    color: Colors.red.withValues(alpha: 0.7),
    borderRadius: BorderRadius.circular(24),
  );

  void _remove(BuildContext context) =>
      context.read<BookmarksBloc>().add(RemoveBookmarkEvent(item.id));

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: _dismissBackground,
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => _remove(context),
      child: _CardBody(
        item: item,
        onTap: () {
          final surah = context.surahById(item.surahId);
          if (surah != null) {
            context.push(RouteNames.surah(surah.id), extra: surah);
          }
        },
        onPlay: () {
          final surah = context.surahById(item.surahId);
          if (surah == null) return;
          context.read<AudioPlayerBloc>().add(
            PlayAyatEvent(surah, item.ayatNumber),
          );
          context.push(RouteNames.player);
        },
        onDelete: () => _remove(context),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.item,
    required this.onTap,
    required this.onPlay,
    required this.onDelete,
  });

  final BookmarkEntity item;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  static const _months = [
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

  static String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]}, ${d.year}';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFav = item.collectionName == 'Favorites';
    final dot = isFav ? AppColors.gold : AppColors.green;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.collectionName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dot,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                '${item.surahName} ${item.surahId}:${item.ayatNumber}',
                style: AppTextStyles.caption(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Text(
              item.arabicSnippet,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.arabicQuran(
                fontSize: 24,
                color: isDark ? AppColors.softGold : scheme.onSurface,
              ).copyWith(height: 1.8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.translationSnippet,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body(context).copyWith(fontSize: 15),
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            _NoteBox(note: item.note, isDark: isDark),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saved ${_fmt(item.createdAt)}',
                  style: AppTextStyles.caption(context),
                ),
              ),
              PlayPill(onTap: onPlay),
              IconButton(
                tooltip: 'Remove',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({required this.note, required this.isDark});

  final String note;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.glass : AppColors.mintSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.sticky_note_2_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              note,
              style: AppTextStyles.body(context).copyWith(
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
