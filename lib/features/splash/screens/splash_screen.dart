import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_vectors.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/islamic_pattern_background.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IslamicPatternBackground(
        opacity: 0.12,
        showMosque: true,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 108,
                height: 108,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: QuranAppColors.emerald,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: QuranAppColors.gold, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: QuranAppColors.gold.withValues(alpha: 0.2),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: SvgPicture.asset(AppVectors.logo),
              ),
              const SizedBox(height: 24),
              Text(
                'Al-Quran AudioBook',
                style: QuranAppTextStyles.headingLarge(context)
                    .copyWith(color: QuranAppColors.gold, fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                'Read • Listen • Understand • Memorize',
                style: QuranAppTextStyles.caption(context)
                    .copyWith(fontSize: 13, letterSpacing: 0.5),
              ),
              const SizedBox(height: 32),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: QuranAppColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
