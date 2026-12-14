import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';

enum BookmarkTab {
  ayahs('Ayahs', AppIcons.bookmark),
  surahs('Surahs', AppIcons.quran),
  favorites('Favorites', Icons.favorite_rounded);

  const BookmarkTab(this.label, this.icon);
  final String label;
  final Object icon;
}
