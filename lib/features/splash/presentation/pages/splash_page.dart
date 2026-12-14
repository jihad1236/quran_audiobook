import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../bloc/splash_cubit.dart';

const double _contentMaxWidth = 520;

/// Full-screen launch splash. Navigation timing lives in [SplashCubit].
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    // SplashCubit is provided by the route (see app_router.dart).
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == SplashStatus.ready,
      listener: (context, state) => context.go(state.nextRoute),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  static const _vignette = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x8802120C), Color(0x4D031E15), Color(0xCC020D09)],
      stops: [0.0, 0.45, 1.0],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final captionStyle = AppTextStyles.caption(context);
    return Scaffold(
      backgroundColor: AppColors.night,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppGradients.night,
          image: DecorationImage(
            image: AppBackgrounds.quranMosquePortrait,
            fit: BoxFit.cover,
          ),
        ),
        child: DecoratedBox(
          decoration: _vignette,
          child: SafeArea(
            child: ResponsiveCenter(
              maxWidth: _contentMaxWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 5),
                    const _LogoEmblem(),
                    const SizedBox(height: 30),
                    const _BrandTitle(),
                    const SizedBox(height: 6),
                    Text(
                      'تلاوة',
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.arabicQuran(
                        fontSize: 34,
                        color: AppColors.softGold,
                      ).copyWith(height: 1.3),
                    ),

                    const Spacer(flex: 5),
                    const _ProgressBar(),
                    const SizedBox(height: 14),
                    Text(
                      'Preparing your library…',
                      style: captionStyle.copyWith(
                        color: const Color(0xCCE3F7ED),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(flex: 4),
                    Text(
                      'Offline library ready · v1.0',
                      style: captionStyle.copyWith(
                        color: Colors.white.withValues(alpha: 0.48),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoEmblem extends StatelessWidget {
  const _LogoEmblem();

  static final _badge = BoxDecoration(
    color: const Color(0xFFF4FBF7),
    borderRadius: BorderRadius.circular(36),
    border: Border.all(
      color: AppColors.softGold.withValues(alpha: 0.45),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.45),
        blurRadius: 48,
        spreadRadius: 4,
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.35),
        blurRadius: 24,
        offset: const Offset(0, 12),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.88, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          width: 150,
          height: 150,
          padding: const EdgeInsets.all(14),
          decoration: _badge,
          child: Image(
            image: AppBackgrounds.appLogo,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          colors: [Colors.white, AppColors.mint, AppColors.softGold],
        ).createShader(rect),
        child: Text(
          'Quran Audiobook',
          textAlign: TextAlign.center,
          style: AppTextStyles.headingLarge(context).copyWith(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.15,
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
        width: 184,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            children: [
              Container(height: 5, color: const Color(0x26FFFFFF)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.15, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    height: 5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.greenBright, AppColors.softGold],
                      ),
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
