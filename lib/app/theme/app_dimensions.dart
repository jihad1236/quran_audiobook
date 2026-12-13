import 'package:flutter/widgets.dart';

/// Layout breakpoints (logical px) shared by every responsive screen.
abstract final class Breakpoints {
  static const double compact = 600; // phones
  static const double medium = 900; // tablets / small windows
  static const double expanded = 1200; // desktop / web
}

/// Max readable content width on large screens.
abstract final class AppDimensions {
  static const double contentMaxWidth = 1100;
  static const double readingMaxWidth = 760;
  static const double pagePadding = 20;
  static const double cardRadius = 20;
  static const double sheetRadius = 28;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isCompact => screenWidth < Breakpoints.compact;
  bool get isMedium =>
      screenWidth >= Breakpoints.compact && screenWidth < Breakpoints.medium;
  bool get isExpanded => screenWidth >= Breakpoints.medium;

  /// Number of grid columns for card grids: 1 phone, 2 tablet, 3 desktop.
  int get gridColumns => isCompact
      ? 1
      : screenWidth < Breakpoints.expanded
      ? 2
      : 3;
}
