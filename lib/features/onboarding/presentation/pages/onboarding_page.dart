import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/constants/app_vectors.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_svg_icon.dart';
import '../../../../core/shared/widgets/responsive_center.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../bloc/onboarding_cubit.dart';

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

  Future<void> _finish() async {
    // Remember it so onboarding is shown on the first launch only.
    await context.read<OnboardingCubit>().complete();
    if (!mounted) return;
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
    // The artwork is dark in both themes, so the content is always light.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: _OnboardingBackground(
          child: SafeArea(
            child: ResponsiveCenter(
              maxWidth: 520,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: Image(
                            image: AppBackgrounds.appLogo,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Quran Audiobook',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.headingSmall(context).copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _finish,
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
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
                    padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.primary, AppColors.emerald],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.gold, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.25),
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
                                borderRadius: BorderRadius.circular(30),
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
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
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
          width: page == index ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: page == index
                ? AppColors.softGold
                : AppColors.greenBright.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

/// The mosque artwork behind every slide.
class _OnboardingBackground extends StatelessWidget {
  const _OnboardingBackground({required this.child});

  /// How far the artwork is raised (as a fraction of the screen height) so the
  /// mosque sits above the text.
  static const double _lift = 0.15;

  /// The colour along the bottom edge of the artwork.
  static const Color _base = Color(0xFF00402A);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: _base),
          Positioned(
            top: -c.maxHeight * _lift,
            left: 0,
            right: 0,
            height: c.maxHeight,
            child: const Image(
              image: AppBackgrounds.onboarding,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.night.withValues(alpha: 0.35),
                  AppColors.night.withValues(alpha: 0.1),
                  _base.withValues(alpha: 0.7),
                  _base,
                  AppColors.night,
                ],
                stops: const [0, 0.45, 0.66, 1 - _lift, 1],
              ),
            ),
          ),
          child,
        ],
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
    final words = slide.title.split(' ');
    final last = words.removeLast();
    final headStyle = AppTextStyles.headingLarge(context).copyWith(
      fontSize: 29,
      fontWeight: FontWeight.w800,
      height: 1.25,
      color: Colors.white,
    );
    return LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: c.maxHeight * 0.04),
                  // Shrinks on short screens so the text stays visible.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: c.maxHeight * 0.36),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _Illustration(iconPath: slide.iconPath),
                    ),
                  ),
                  SizedBox(height: (c.maxHeight * 0.11).clamp(20.0, 80.0)),
                  Text(
                    'STEP $step OF $total',
                    style: AppTextStyles.caption(context).copyWith(
                      color: AppColors.softGold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${words.join(' ')} '),
                        TextSpan(
                          text: last,
                          style: const TextStyle(color: AppColors.softGold),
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
                      color: Colors.white.withValues(alpha: 0.85),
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

/// Icon tile inside soft rings, with two floating feature chips.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.iconPath});

  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final d in const [280.0, 224.0, 170.0])
            Positioned(
              left: (320 - d) / 2,
              top: (210 - d) / 2,
              width: d,
              height: d,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greenBright.withValues(alpha: 0.06),
                  border: Border.all(
                    color: AppColors.greenBright.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, AppColors.mint],
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: AppSvgIcon(iconPath, size: 52, color: AppColors.primary),
          ),
          const Positioned(
            top: -4,
            left: 0,
            child: _FloatChip(icon: Icons.mic_rounded, label: 'Top reciters'),
          ),
          const Positioned(
            bottom: -4,
            right: 0,
            child: _FloatChip(
              icon: Icons.cloud_download_rounded,
              label: 'Available offline',
              gold: true,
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
    this.gold = false,
  });

  final IconData icon;
  final String label;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final accent = gold ? AppColors.gold : AppColors.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 7, 16, 7),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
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
              color: accent.withValues(alpha: 0.2),
            ),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.body(context).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}
