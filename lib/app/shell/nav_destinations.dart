import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';

/// The five top-level tabs, in `StatefulShellRoute` branch order.
const List<({Object icon, String label})> navDestinations = [
  (icon: Icons.home_rounded, label: 'Home'),
  (icon: AppIcons.quran, label: 'Quran'),
  (icon: Icons.bookmark_rounded, label: 'Bookmarks'),
  (icon: Icons.explore_rounded, label: 'Explore'),
  (icon: Icons.person_rounded, label: 'Profile'),
];
