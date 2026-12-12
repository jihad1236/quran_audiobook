import 'package:flutter/material.dart';

import '../../../core/constants/app_vectors.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/islamic_pattern_background.dart';
import '../../navigation/screens/main_shell_screen.dart';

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

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      body: IslamicPatternBackground(
        opacity: 0.08,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: QuranAppColors.softGold),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: QuranAppColors.emerald,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: QuranAppColors.gold,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: AppSvgIcon(
                              slide.iconPath,
                              size: 52,
                              color: QuranAppColors.gold,
                            ),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: QuranAppTextStyles.headingLarge(context),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: QuranAppTextStyles.body(context).copyWith(
                              color: QuranAppColors.muted,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Row(
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(right: 6),
                          width: _page == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == index
                                ? QuranAppColors.gold
                                : QuranAppColors.muted.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: isLast
                          ? _finish
                          : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                            ),
                      style: FilledButton.styleFrom(
                        backgroundColor: QuranAppColors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(isLast ? 'Get Started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
