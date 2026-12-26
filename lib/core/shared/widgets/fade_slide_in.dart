import 'package:flutter/material.dart';

import '../../../app/router/app_transitions.dart';

/// One-shot entrance: [child] fades in while rising into place. Give siblings
/// increasing [order] values to stagger them.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  // The delay is part of the animation, so no timer outlives the widget.
  late final Duration _delay = AppMotion.stagger * widget.order;
  late final Duration _total = _delay + AppMotion.entrance;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: Interval(
      _delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: AppMotion.enter,
    ),
  );
  late final Animation<Offset> _offset = Tween(
    begin: const Offset(0, 24),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    alwaysIncludeSemantics: true,
    child: AnimatedBuilder(
      animation: _offset,
      child: widget.child,
      builder: (_, child) =>
          Transform.translate(offset: _offset.value, child: child),
    ),
  );
}
