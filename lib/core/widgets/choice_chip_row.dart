import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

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
  final IconData? Function(T)? iconOf;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? QuranAppColors.gold : QuranAppColors.primary;
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final v = values[i];
          final active = v == selected;
          final fg = active
              ? (isDark ? QuranAppColors.deepGreen : Colors.white)
              : Theme.of(context).colorScheme.onSurface;
          final icon = iconOf?.call(v);
          return Material(
            color: active ? fill : Theme.of(context).colorScheme.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: active
                    ? fill
                    : (isDark
                          ? QuranAppColors.darkBorder
                          : QuranAppColors.lightBorder),
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(v),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: active ? fg : fill),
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
