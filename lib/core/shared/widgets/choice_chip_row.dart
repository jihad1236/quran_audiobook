import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import 'app_icon.dart';

/// Horizontally scrollable single-select pills.
class ChoiceChipRow<T> extends StatelessWidget {
  const ChoiceChipRow({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.iconOf,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;
  final Object? Function(T)? iconOf;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? AppColors.greenBright : AppColors.primaryDark;
    final surface = Theme.of(context).colorScheme.surface;
    final ink = Theme.of(context).colorScheme.onSurface;
    final idleBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final v = values[i];
          final active = v == selected;
          final fg = active ? Colors.white : ink;
          final icon = iconOf?.call(v);
          return Material(
            color: active ? fill : surface,
            shape: StadiumBorder(
              side: BorderSide(color: active ? fill : idleBorder),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(v),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      AppIcon(icon, size: 20, color: active ? fg : fill),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      labelOf(v),
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
