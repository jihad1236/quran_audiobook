import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Whether the router has a page to go back to (false outside a router).
bool canGoBack(BuildContext context) =>
    GoRouter.maybeOf(context)?.canPop() ?? false;

bool isDarkCtx(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Minimal rounded card with a soft blurred emerald backdrop.
class ToolCard extends StatelessWidget {
  const ToolCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 12),
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.highlight = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool highlight;

  static final _blurFilter = ImageFilter.blur(
    sigmaX: 12,
    sigmaY: 12,
    tileMode: TileMode.mirror,
  );
  static final _shadow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    final border = highlight
        ? AppColors.green
        : (dark ? AppColors.darkBorder : AppColors.lightBorder);
    final borderRadius = BorderRadius.circular(radius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(color: border, width: highlight ? 1.5 : 1),
        boxShadow: dark ? null : _shadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ImageFiltered(imageFilter: _blurFilter),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: borderRadius,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Deep-green gradient surface with the decorative corner circle.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.circleAlignment = Alignment.topRight,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Alignment circleAlignment;

  static final _radius = BorderRadius.circular(28);
  static final _shadow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.25),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: _radius,
        boxShadow: _shadow,
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            // The artwork's right side: the mandala, fading into plain green
            // on the left.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AppBackgrounds.playerMandala,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Circular white icon button used in screen headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color,
    this.tooltip,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: dark ? AppColors.glass : AppColors.paper,
        shape: const CircleBorder(),
        elevation: dark ? 0 : 2,
        shadowColor: AppColors.primary.withValues(alpha: 0.15),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: color ?? (dark ? Colors.white : AppColors.primaryDark),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mint-wash page with a circular back button + centred title header.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: dark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: canGoBack(context)
                          ? RoundIconButton(
                              icon: Icons.arrow_back_rounded,
                              tooltip: 'Back',
                              onTap: () => GoRouter.maybeOf(context)?.pop(),
                            )
                          : null,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.headingMedium(context)
                                .copyWith(fontSize: 20),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: AppTextStyles.caption(context),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: 40, child: trailing),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient-circle/rounded icon tile.
class GradientIcon extends StatelessWidget {
  const GradientIcon(
    this.icon, {
    super.key,
    this.size = 44,
    this.circle = false,
  });
  final IconData icon;
  final double size;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}

/// Pill choice chip (gradient when selected, white otherwise).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.brand : null,
          color: selected ? null : (dark ? AppColors.glass : AppColors.paper),
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? null
              : Border.all(
                  color: dark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: selected
                ? Colors.white
                : (dark ? Colors.white : AppColors.slate),
          ),
        ),
      ),
    );
  }
}

TextStyle arabicStyle(BuildContext context, {double size = 24}) =>
    AppTextStyles.arabicQuran(
      fontSize: size,
      color: isDarkCtx(context) ? AppColors.softGold : AppColors.primaryDark,
    ).copyWith(height: 1.9);

Widget sectionTitle(BuildContext context, String t) => Padding(
  padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
  child: Text(t, style: AppTextStyles.headingMedium(context)),
);

Widget pageHeader(BuildContext context, String title, String subtitle) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.headingLarge(context)),
          Text(subtitle, style: AppTextStyles.caption(context)),
        ],
      ),
    );

/// Pill search box with debounce-free submit.
class SubmitSearch extends StatelessWidget {
  const SubmitSearch({
    super.key,
    required this.hint,
    required this.onSubmit,
    this.controller,
  });
  final String hint;
  final ValueChanged<String> onSubmit;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(
        color: dark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    );
    return Container(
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
        onSubmitted: onSubmit,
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
    );
  }
}

final _timePattern = RegExp(
  r'(\d{1,2}):(\d{2})(?:\s*(AM|PM))?',
  caseSensitive: false,
);

/// Converts 24-hour (or 12-hour) strings like `18:45` or `05:12` to `6:45 PM`.
String format12Hour(String raw) {
  final m = _timePattern.firstMatch(raw.trim());
  if (m == null) return raw;
  final hour = int.parse(m.group(1)!);
  final minute = m.group(2)!;
  final existingPeriod = m.group(3)?.toUpperCase();
  if (existingPeriod != null) {
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:$minute $existingPeriod';
  }
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '$displayHour:$minute $period';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `Mon` for an ISO date, or empty when it cannot be read.
String weekdayName(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? '' : _weekdays[d.weekday - 1];
}

/// `8 Feb` for an ISO date; the text itself when it cannot be read.
String shortDate(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : '${d.day} ${_months[d.month - 1]}';
}
