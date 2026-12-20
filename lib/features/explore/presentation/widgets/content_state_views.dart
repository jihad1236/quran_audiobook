import 'package:flutter/material.dart';

import '../../../../core/shared/widgets/app_shimmer.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class ContentLoading extends StatelessWidget {
  const ContentLoading({super.key});

  @override
  Widget build(BuildContext context) => const ShimmerListSkeleton(
    itemCount: 5,
    shrinkWrap: true,
    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
  );
}

class ContentError extends StatelessWidget {
  const ContentError({super.key, required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            message ?? 'Something went wrong. Check your connection.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body(context),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

/// Horizontal pill row height used by the hadith / dua category chips.
const double kChipRowHeight = 46;
