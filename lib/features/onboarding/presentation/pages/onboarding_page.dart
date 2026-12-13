import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_vectors.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_svg_icon.dart';
import '../../../../core/shared/widgets/responsive_center.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.iconPath,
  });

  final String title;
  final String subtitle;
  final String iconPath;
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  final ValueNotifier<int> _page = ValueNotifier<int>(0);

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      title: 'Discover the Quran',
      subtitle: 'Explore all 114 Surahs and 6,236 Ayat in an elegant, distraction-free Islamic reading interface.',
      iconPath: AppVectors.quran,
    ),
    _OnboardingSlide(
      title: 'Listen to Every Ayat',
      subtitle: 'Synchronized verse-by-verse audio playback highlights each Ayat automatically as you listen.',
      iconPath: AppVectors.headphones,
    ),
    _OnboardingSlide(
      title: 'Read and Understand',
      subtitle: 'Follow Arabic Uthmani script alongside English, Bangla translations, transliteration, and Tafsir.',
      iconPath: AppVectors.audio,
    ),
    _OnboardingSlide(
      title: 'Continue Your Journey',
      subtitle: 'Save bookmarks, track memorization ranges, set daily goals, and download Surahs for offline listening.',
      iconPath: AppVectors.bookmark,
    ),
  ];

  void _finish() {
    context.go(RouteNames.home);
  }

  @override
  void dispose() {
    _controller.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: 520,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          gradient: AppGradients.brand,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: SvgPicture.asset(
                          AppVectors.logo,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Tilawa',
                        style: AppTextStyles.headingSmall(context).copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.primaryDark,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.softGold
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (index) => _page.value = index,
                    itemBuilder: (context, index) => _SlideView(
                      slide: _slides[index],
                      step: index + 1,
                      total: _slides.length,
                    ),
                  ),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: _page,
                  builder: (_, page, _) =>
                      _PageDots(page: page, count: _slides.length),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppGradients.brand,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _page,
                      builder: (context, page, _) {
                        final isLast = page == _slides.length - 1;
                        return FilledButton(
                          onPressed: isLast
                              ? _finish
                              : () => _controller.nextPage(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOut,
                                ),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(isLast ? 'Get Started' : 'Next'),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: page == index ? 32 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: page == index ? AppGradients.brand : null,
            color: page == index
                ? null
                : AppColors.greenBright.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.step,
    required this.total,
  });

  final _OnboardingSlide slide;
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final words = slide.title.split(' ');
    final last = words.removeLast();
    final headStyle = AppTextStyles.headingLarge(context).copyWith(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.25,
      color: isDark ? Colors.white : AppColors.darkText,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final art = (c.maxHeight * 0.55).clamp(180.0, 300.0);
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Illustration(
                    size: art,
                    iconPath: slide.iconPath,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'STEP $step OF $total',
                    style: AppTextStyles.caption(context).copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${words.join(' ')} '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: RepaintBoundary(
                            child: ShaderMask(
                              shaderCallback: (r) => const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.greenBright,
                                ],
                              ).createShader(r),
                              child: Text(
                                last,
                                style: headStyle.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: headStyle,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    slide.subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 15,
                      height: 1.65,
                      color: isDark ? Colors.white70 : AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.size,
    required this.iconPath,
    required this.isDark,
  });

  final double size;
  final String iconPath;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ring = AppColors.greenBright.withValues(alpha: 0.35);
    return SizedBox(
      width: size + 20,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isDark ? AppColors.glass : AppColors.mint,
                  AppColors.greenBright.withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
          for (final f in const [0.82, 0.68])
            Container(
              width: size * f,
              height: size * f,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ring),
              ),
            ),
          Container(
            width: size * 0.42,
            height: size * 0.42,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceElevated : Colors.white,
              borderRadius: BorderRadius.circular(size * 0.14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: AppSvgIcon(
              iconPath,
              size: size * 0.18,
              color: isDark ? AppColors.softGold : AppColors.primary,
            ),
          ),
          Positioned(
            top: size * 0.1,
            left: 0,
            child: _FloatChip(
              icon: Icons.mic_rounded,
              label: 'Top reciters',
              isDark: isDark,
            ),
          ),
          Positioned(
            bottom: size * 0.1,
            right: 0,
            child: _FloatChip(
              icon: Icons.cloud_download_rounded,
              label: 'Available offline',
              gold: true,
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatChip extends StatelessWidget {
  const _FloatChip({
    required this.icon,
    required this.label,
    required this.isDark,
    this.gold = false,
  });

  final IconData icon;
  final String label;
  final bool isDark;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final accent = gold ? AppColors.gold : AppColors.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.15),
            ),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.body(context).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}
