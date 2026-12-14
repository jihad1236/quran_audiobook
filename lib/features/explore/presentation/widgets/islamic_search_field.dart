import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../pages/explore_common.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Pill search box (same look as [SubmitSearch]) that reports both typing
/// (to be debounced by the cubit) and keyboard submit.
class IslamicSearchField extends StatelessWidget {
  const IslamicSearchField({
    super.key,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(
        color: dark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: dark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: dark ? AppColors.glass : AppColors.paper,
            border: border,
            enabledBorder: border,
            focusedBorder: border,
            prefixIcon: const AppIcon(AppIcons.search, color: AppColors.green),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }
}
