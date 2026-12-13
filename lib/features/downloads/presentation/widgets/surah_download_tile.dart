import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../bloc/downloads/downloads_bloc.dart';

class SurahDownloadTile extends StatelessWidget {
  const SurahDownloadTile({
    super.key,
    required this.surah,
    required this.reciter,
  });
  final SurahEntity surah;
  final ReciterEntity reciter;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, DownloadItemEntity?>(
      selector: (s) => s.find(surah.id, reciter.id),
      builder: (context, d) => _SurahDownloadView(
        surah: surah,
        d: d,
        onDownload: () => context.read<DownloadsBloc>().add(
          StartDownloadEvent(surah, reciter),
        ),
      ),
    );
  }
}

class _SurahDownloadView extends StatelessWidget {
  const _SurahDownloadView({
    required this.surah,
    required this.d,
    required this.onDownload,
  });
  final SurahEntity surah;
  final DownloadItemEntity? d;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dl = d;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? AppColors.glass : AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${surah.id}',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  surah.nameEnglish,
                  style: AppTextStyles.headingSmall(context),
                ),
                Text(
                  '${surah.totalAyat} Ayat',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          switch (dl?.status) {
            DownloadStatus.completed => const Icon(
              Icons.offline_pin_rounded,
              color: AppColors.primary,
            ),
            DownloadStatus.downloading => SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: dl!.progress == 0 ? null : dl.progress,
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            ),
            _ => IconButton(
              icon: const Icon(
                Icons.download_rounded,
                color: AppColors.primary,
              ),
              onPressed: onDownload,
            ),
          },
        ],
      ),
    );
  }
}
