import 'package:flutter/material.dart';

import '../../constants/app_vectors.dart';
import '../../../app/theme/app_colors.dart';
import 'app_svg_icon.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? AppColors.darkSurface : Colors.white;
    OutlineInputBorder border([Color? c]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(
        color: c ?? (isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
    );
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(AppColors.primary),
        prefixIcon: const Padding(
          padding: EdgeInsets.all(15),
          child: AppSvgIcon(
            AppVectors.search,
            size: 22,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
