import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_shimmer.dart';

/// Shimmer placeholder used while an explore tool loads.
class ExploreLoadingView extends StatelessWidget {
  const ExploreLoadingView({super.key});

  @override
  Widget build(BuildContext context) => const ShimmerListSkeleton(
    itemCount: 4,
    shrinkWrap: true,
    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
  );
}

/// Error message with a Retry button (same look as the legacy AsyncView).
class ExploreErrorView extends StatelessWidget {
  const ExploreErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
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
            message,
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
