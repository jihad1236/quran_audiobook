import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class PlayPill extends StatelessWidget {
  const PlayPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Play',
    visualDensity: VisualDensity.compact,
    onPressed: onTap,
    icon: const Icon(
      Icons.play_arrow_rounded,
      color: AppColors.primary,
      size: 28,
    ),
  );
}
