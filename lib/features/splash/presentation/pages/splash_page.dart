import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/constants/app_vectors.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';

const double _contentMaxWidth = 520;

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      context.go(RouteNames.onboarding);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final captionStyle = AppTextStyles.caption(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.night,
          image: DecorationImage(
            image: AppBackgrounds.quranMosquePortrait,
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.22),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: _contentMaxWidth,
            child: Column(
              children: [
                const Spacer(flex: 5),
                Container(
                  width: 114,
                  height: 114,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: AppColors.glass,
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(color: AppColors.darkBorder),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.night.withValues(alpha: 0.4),
                        blurRadius: 32,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: SvgPicture.asset(
                    AppVectors.logo,
                    colorFilter: const ColorFilter.mode(
                      AppColors.greenLight,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                RepaintBoundary(
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      colors: [
                        Colors.white,
                        AppColors.mint,
                        AppColors.greenLight,
                      ],
                    ).createShader(rect),
                    child: Text(
                      'Tilawa',
                      style: AppTextStyles.headingLarge(context).copyWith(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تلاوة',
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.headingMedium(context).copyWith(
                    color: AppColors.softGold,
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'LISTEN · RECITE · REMEMBER',
                  style: captionStyle.copyWith(
                    color: AppColors.greenLight.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                  ),
                ),
                const Spacer(flex: 5),
                const _ProgressBar(),
                const SizedBox(height: 14),
                Text(
                  'Preparing your library…',
                  style: captionStyle.copyWith(
                    color: AppColors.greenLight.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
                const Spacer(flex: 3),
                Text(
                  'Offline library ready · v1.0',
                  style: captionStyle.copyWith(
                    color: AppColors.greenLight.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 176,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            children: [
              Container(height: 4, color: AppColors.glass),
              FractionallySizedBox(
                widthFactor: 0.66,
                child: Container(
                  height: 4,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.greenLight, AppColors.softGold],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
