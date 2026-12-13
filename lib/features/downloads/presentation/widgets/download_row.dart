import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../bloc/downloads/downloads_bloc.dart';

class DownloadRow extends StatelessWidget {
  const DownloadRow({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, DownloadItemEntity?>(
      selector: (s) => s.byId(id),
      builder: (context, item) =>
          item == null ? const SizedBox.shrink() : _DownloadRowView(item: item),
    );
  }
}

class _DownloadRowView extends StatelessWidget {
  const _DownloadRowView({required this.item});
  final DownloadItemEntity item;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DownloadsBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = item.status == DownloadStatus.completed;
    final paused = item.status == DownloadStatus.paused;
    final running = item.status == DownloadStatus.downloading;
    final pct = (item.progress * 100).round();
    final subtitle = switch (item.status) {
      DownloadStatus.completed => '${item.reciterName} · ${item.totalMb} MB',
      DownloadStatus.downloading =>
        '$pct% · ${(item.totalMb * item.progress).toStringAsFixed(1)} MB of ${item.totalMb} MB',
      DownloadStatus.paused => 'Paused · $pct%',
      DownloadStatus.notStarted => 'Not downloaded',
    };
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: paused
                  ? (isDark ? AppColors.glass : AppColors.mintSoft)
                  : (isDark ? AppColors.glass : AppColors.mint),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${item.surahId}',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.surahName,
                  style: AppTextStyles.headingSmall(context),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(context).copyWith(
                    color: paused ? AppColors.gold : null,
                    fontWeight: paused ? FontWeight.w600 : null,
                  ),
                ),
                if (running || paused) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: item.progress,
                    minHeight: 6,
                    color: paused ? AppColors.gold : AppColors.greenBright,
                    backgroundColor: AppColors.mint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (running)
            _RoundAction(
              icon: Icons.pause_rounded,
              filled: false,
              onTap: () => bloc.add(PauseDownloadEvent(item.id)),
            ),
          if (paused)
            _RoundAction(
              icon: Icons.play_arrow_rounded,
              filled: true,
              onTap: () => bloc.add(ResumeDownloadEvent(item.id)),
            ),
          if (running || paused) const SizedBox(width: 4),
          IconButton(
            tooltip: done ? 'Delete' : 'Cancel',
            icon: Icon(
              done ? Icons.delete_outline_rounded : Icons.close_rounded,
              color: AppColors.muted,
            ),
            onPressed: () => bloc.add(DeleteDownloadEvent(item.id)),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.filled,
    required this.onTap,
  });
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    customBorder: const CircleBorder(),
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: filled ? AppGradients.brand : null,
        color: filled ? null : AppColors.mintSoft,
        border: filled ? null : Border.all(color: AppColors.lightBorder),
      ),
      child: Icon(
        icon,
        size: 22,
        color: filled ? Colors.white : AppColors.primaryDark,
      ),
    ),
  );
}
