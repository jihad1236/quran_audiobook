import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/shared/widgets/fade_slide_in.dart';
import '../../../../core/shared/widgets/responsive_center.dart';

/// Shared layout: gradient banner with logo and title, form card below.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;

  /// Strength of the artwork behind every auth page: raise for a stronger one, lower for a fainter one.
  static const double _backgroundOpacity = 0.14;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              // Slightly enlarged to crop the artwork's rounded corners.
              child: ClipRect(
                child: Transform.scale(
                  scale: 1.08,
                  child: Image(
                    image: AppBackgrounds.quranMosquePortrait,
                    fit: BoxFit.cover,
                    opacity: const AlwaysStoppedAnimation(_backgroundOpacity),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  _Banner(title: title, subtitle: subtitle, onBack: onBack),
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: ResponsiveCenter(
                      maxWidth: 440,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            FadeSlideIn(
                              order: 3,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withValues(
                                        alpha: 0.12,
                                      ),
                                      blurRadius: 30,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: child,
                              ),
                            ),
                            if (footer != null) ...[
                              const SizedBox(height: 18),
                              FadeSlideIn(order: 4, child: footer!),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.title, required this.subtitle, this.onBack});

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        image: DecorationImage(
          image: AppBackgrounds.playerMandala,
          fit: BoxFit.cover,
          opacity: 0.6,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 56),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    FadeSlideIn(
                      child: Container(
                        width: 80,
                        height: 80,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Image(image: AppBackgrounds.appLogo),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideIn(
                      order: 1,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.headingLarge(context)
                            .copyWith(color: Colors.white, fontSize: 26),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FadeSlideIn(
                      order: 2,
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(
                          context,
                        ).copyWith(color: Colors.white.withValues(alpha: 0.82)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onBack != null)
              Positioned(
                left: 8,
                top: 8,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
