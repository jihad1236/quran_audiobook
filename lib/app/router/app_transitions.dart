import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

/// Single source of truth for motion: durations and curves used app-wide.
class AppMotion {
  AppMotion._();

  static const Duration page = Duration(milliseconds: 340);
  static const Duration tab = Duration(milliseconds: 260);
  static const Duration fade = Duration(milliseconds: 400);
  static const Duration entrance = Duration(milliseconds: 450);
  static const Duration stagger = Duration(milliseconds: 80);
  static const Duration swap = Duration(milliseconds: 220);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
}

/// Standard push transition: incoming page slides in from the right with a
/// fade, the page underneath parallaxes slightly left and dims. Used on every
/// platform that does not have a native transition worth keeping.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Duration get reverseTransitionDuration => AppMotion.page;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );
    final leave = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(-0.25, 0),
      ).animate(leave),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.6).animate(leave),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.3, 0),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0, 0.7, curve: Curves.easeOut),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Theme-level builders: native swipe-back on Apple platforms, shared motion
/// everywhere else.
const PageTransitionsTheme appPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: AppPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.windows: AppPageTransitionsBuilder(),
    TargetPlatform.linux: AppPageTransitionsBuilder(),
    TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
  },
);

/// Cross-fade page for splash -> onboarding -> shell.
CustomTransitionPage<void> fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppMotion.fade,
      reverseTransitionDuration: AppMotion.fade,
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      ),
    );

/// Bottom sheet style slide-up for the full-screen player.
CustomTransitionPage<void> slideUpPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppMotion.page,
      reverseTransitionDuration: AppMotion.page,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );

/// Keeps every tab alive (like IndexedStack) but cross-fades with a small
/// upward drift when the selected tab changes.
class AnimatedBranchContainer extends StatelessWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (var i = 0; i < children.length; i++)
        _FadeBranch(active: i == currentIndex, child: children[i]),
    ],
  );
}

class _FadeBranch extends StatefulWidget {
  const _FadeBranch({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_FadeBranch> createState() => _FadeBranchState();
}

class _FadeBranchState extends State<_FadeBranch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.tab,
    value: widget.active ? 1 : 0,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exit,
  );

  @override
  void didUpdateWidget(_FadeBranch old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) {
      widget.active ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final hidden = _c.isDismissed;
      return Offstage(
        offstage: hidden,
        child: TickerMode(
          enabled: !hidden,
          child: IgnorePointer(
            ignoring: !widget.active,
            child: FadeTransition(
              opacity: _curve,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.015),
                  end: Offset.zero,
                ).animate(_curve),
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
}
