import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../domain/repositories/downloads_repository.dart';

class DownloadsHeader extends StatelessWidget {
  const DownloadsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: canPop
              ? _CircleBackButton(onTap: () => context.pop())
              : null,
        ),
        Expanded(
          child: Text(
            'Downloads',
            textAlign: TextAlign.center,
            style: AppTextStyles.headingMedium(
              context,
            ).copyWith(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : Colors.white,
      shape: const CircleBorder(),
      elevation: isDark ? 0 : 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 22,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ),
    );
  }
}

class DownloadsSectionLabel extends StatelessWidget {
  const DownloadsSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 26, 0, 12),
    child: Text(
      text.toUpperCase(),
      style: AppTextStyles.caption(
        context,
      ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.6, fontSize: 13),
    ),
  );
}

class DownloadsUnsupportedCard extends StatelessWidget {
  const DownloadsUnsupportedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: AppColors.muted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                downloadsUnsupportedMessage,
                style: AppTextStyles.headingSmall(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
