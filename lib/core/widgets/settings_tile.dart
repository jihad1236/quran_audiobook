import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: QuranAppColors.gold.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: QuranAppColors.gold),
      ),
      title: Text(title, style: QuranAppTextStyles.headingSmall(context)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: QuranAppTextStyles.caption(context)),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : const Icon(
                  Icons.chevron_right_rounded,
                  color: QuranAppColors.muted,
                )),
    );
  }
}
