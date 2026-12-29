import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

/// Banner, avatar and account name that collapse into a pinned top bar while
/// the page scrolls, with the avatar and name moving to the top left.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit?>()?.state;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(
        name: user == null || user.name.isEmpty ? 'Muslim User' : user.name,
        email: user?.email ?? 'Alhamdulillah',
        topPadding: MediaQuery.paddingOf(context).top,
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HeaderDelegate({
    required this.name,
    required this.email,
    required this.topPadding,
  });

  final String name;
  final String email;
  final double topPadding;

  static const double _banner = 190;
  static const double _bar = 64;
  static const double _expanded = 324;
  static const double _avatar = 120;
  static const double _smallAvatar = 42;

  @override
  double get maxExtent => topPadding + _expanded;

  @override
  double get minExtent => topPadding + _bar;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // The avatar leads, so the name never runs into it on the way up.
    final a = Curves.easeOutCubic.transform(t);
    double mix(double from, double to, double by) => from + (to - from) * by;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Turns white as the text moves up onto the banner.
    final onBanner = ((t - 0.45) / 0.25).clamp(0.0, 1.0);
    final nameColor = Color.lerp(
      isDark ? Colors.white : AppColors.darkText,
      Colors.white,
      onBanner,
    );
    final emailColor = Color.lerp(
      isDark ? Colors.white70 : AppColors.slate,
      Colors.white70,
      onBanner,
    );
    final align = Alignment.lerp(Alignment.center, Alignment.centerLeft, t)!;

    return LayoutBuilder(
      builder: (context, box) {
        final size = mix(_avatar, _smallAvatar, a);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topPadding + mix(_banner, _bar, t),
              child: _Banner(radius: mix(40, 18, t)),
            ),
            Positioned(
              top:
                  topPadding + mix(_banner - _avatar / 2, (_bar - size) / 2, a),
              left: mix((box.maxWidth - _avatar) / 2, 16, a),
              width: size,
              height: size,
              child: _Avatar(size: size),
            ),
            Positioned(
              top: topPadding + mix(_banner + 68, 8, t),
              left: mix(16, 16 + _smallAvatar + 12, t),
              right: mix(16, 68, t),
              height: mix(58, 48, t),
              child: Align(
                alignment: align,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: align,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: t < 0.5
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.headingLarge(
                          context,
                        ).copyWith(fontSize: mix(24, 17, t), color: nameColor),
                      ),
                      Text(
                        email,
                        style: AppTextStyles.body(
                          context,
                        ).copyWith(fontSize: mix(14, 12, t), color: emailColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: topPadding + 12,
              right: 16,
              child: const _SettingsButton(),
            ),
          ],
        );
      },
    );
  }

  @override
  bool shouldRebuild(_HeaderDelegate old) =>
      old.name != name || old.email != email || old.topPadding != topPadding;
}

class _Banner extends StatelessWidget {
  const _Banner({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: AppGradients.hero,
      image: DecorationImage(
        image: AppBackgrounds.playerMandala,
        fit: BoxFit.cover,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(size / 30),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.25),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.mint,
      ),
      child: Center(
        child: AppIcon(
          AppIcons.profile,
          size: size * 0.53,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.glass,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: () => context.push(RouteNames.settings),
      child: const SizedBox(
        width: 40,
        height: 40,
        child: Icon(Icons.settings_rounded, color: Colors.white, size: 20),
      ),
    ),
  );
}

class EditProfileButton extends StatelessWidget {
  const EditProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.push(RouteNames.editProfile),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Text(
              'Edit profile',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
