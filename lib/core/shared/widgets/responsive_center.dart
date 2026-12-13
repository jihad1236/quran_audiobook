import 'package:flutter/material.dart';

import '../../../app/theme/app_dimensions.dart';

/// Centers [child] and caps its width on large screens (web/tablet/desktop).
/// On phones it is a no-op, so the mobile layout is untouched.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = AppDimensions.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
