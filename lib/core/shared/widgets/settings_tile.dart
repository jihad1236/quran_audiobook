import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  static final _iconDecoration = BoxDecoration(
    color: AppColors.gold.withValues(alpha: 0.14),
    borderRadius: BorderRadius.circular(12),
  );

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: _iconDecoration,
        child: Icon(icon, size: 20, color: AppColors.gold),
      ),
      title: Text(title, style: AppTextStyles.headingSmall(context)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTextStyles.caption(context)),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.muted,
                )),
    );
  }
}
