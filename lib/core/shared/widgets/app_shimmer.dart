import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import 'app_card.dart';

/// Translates a linear gradient horizontally across a widget without
/// allocating an offscreen `ShaderMask` layer (smooth 60/120fps).
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>()?.animation;

  @override
  bool updateShouldNotify(_ShimmerScope old) => animation != old.animation;
}

/// Global shimmer host built from the app's core emerald/mint color gradients.
///
/// Shares a single [AnimationController] across all descendant [ShimmerBox]
/// widgets so complex skeleton layouts animate in sync with minimal overhead.
class AppShimmer extends StatefulWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Widget child;
  final Duration duration;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _ShimmerScope(animation: _controller, child: widget.child),
  );
}

/// Single shimmering placeholder block using the app's core green/mint
/// gradient palette (adapts automatically to light and dark themes).
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
    this.isCircle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool isCircle;

  static LinearGradient _gradientFor(bool isDark, double t) {
    // Slide from -1.5 to +1.5 so the highlight sweeps smoothly across the box.
    final slide = -1.5 + t * 3.0;
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: isDark
          ? const [
              AppColors.darkSurface,
              AppColors.darkSurfaceElevated,
              Color(0xFF176B4B),
              AppColors.darkSurfaceElevated,
              AppColors.darkSurface,
            ]
          : const [
              AppColors.mint,
              AppColors.mintWash,
              Color(0xFFB3E8D0),
              AppColors.mintWash,
              AppColors.mint,
            ],
      stops: const [0.0, 0.32, 0.5, 0.68, 1.0],
      transform: _SlidingGradientTransform(slide),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final animation = _ShimmerScope.maybeOf(context);
    final shape = isCircle ? BoxShape.circle : BoxShape.rectangle;
    final borderRadius = isCircle ? null : BorderRadius.circular(radius);

    if (animation == null) {
      return AppShimmer(
        child: ShimmerBox(
          width: width,
          height: height,
          radius: radius,
          isCircle: isCircle,
        ),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) => Container(
        width: isCircle ? height : width,
        height: height,
        decoration: BoxDecoration(
          shape: shape,
          borderRadius: borderRadius,
          gradient: _gradientFor(isDark, animation.value),
        ),
      ),
    );
  }
}

/// Reusable shimmering card placeholder (for Daily Ayat, Tafsir, Insights, etc.).
class ShimmerCardSkeleton extends StatelessWidget {
  const ShimmerCardSkeleton({
    super.key,
    this.lines = 3,
    this.padding = const EdgeInsets.all(20),
    this.wrapInCard = true,
  });

  final int lines;
  final EdgeInsetsGeometry padding;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Row(
          children: [
            ShimmerBox(height: 14, width: 110, radius: 7),
            Spacer(),
            ShimmerBox(height: 28, width: 28, isCircle: true),
            SizedBox(width: 8),
            ShimmerBox(height: 28, width: 28, isCircle: true),
          ],
        ),
        const SizedBox(height: 16),
        const Align(
          alignment: Alignment.centerRight,
          child: ShimmerBox(height: 22, width: 230, radius: 8),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < lines; i++) ...[
          ShimmerBox(
            height: 12,
            width: i == lines - 1 ? 180 : double.infinity,
            radius: 6,
          ),
          if (i != lines - 1) const SizedBox(height: 8),
        ],
      ],
    );

    return AppShimmer(
      child: wrapInCard
          ? AppCard(padding: padding, child: content)
          : Padding(padding: padding, child: content),
    );
  }
}

/// Reusable shimmering list placeholder (Surahs, Search, Explore, Duas, Hadith).
class ShimmerListSkeleton extends StatelessWidget {
  const ShimmerListSkeleton({
    super.key,
    this.itemCount = 6,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.shrinkWrap = false,
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const AppCard(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              ShimmerBox(height: 44, width: 44, radius: 14),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(height: 14, width: 140, radius: 7),
                    SizedBox(height: 8),
                    ShimmerBox(height: 11, width: 200, radius: 6),
                  ],
                ),
              ),
              SizedBox(width: 12),
              ShimmerBox(height: 22, width: 56, radius: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable shimmering skeleton for Ayat reader lists.
class ShimmerAyatListSkeleton extends StatelessWidget {
  const ShimmerAyatListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, _) => const AppCard(
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ShimmerBox(height: 28, width: 42, radius: 10),
                  Spacer(),
                  ShimmerBox(height: 28, width: 28, isCircle: true),
                  SizedBox(width: 8),
                  ShimmerBox(height: 28, width: 28, isCircle: true),
                  SizedBox(width: 8),
                  ShimmerBox(height: 28, width: 28, isCircle: true),
                ],
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ShimmerBox(height: 24, width: 250, radius: 8),
              ),
              SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ShimmerBox(height: 24, width: 180, radius: 8),
              ),
              SizedBox(height: 16),
              ShimmerBox(height: 12, width: double.infinity, radius: 6),
              SizedBox(height: 8),
              ShimmerBox(height: 12, width: 220, radius: 6),
            ],
          ),
        ),
      ),
    );
  }
}
