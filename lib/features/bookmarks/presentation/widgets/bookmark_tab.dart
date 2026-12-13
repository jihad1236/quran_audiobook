import 'package:flutter/material.dart';

enum BookmarkTab {
  ayahs('Ayahs', Icons.bookmark_rounded),
  surahs('Surahs', Icons.menu_book_rounded),
  favorites('Favorites', Icons.favorite_rounded),
  notes('Notes', Icons.sticky_note_2_rounded);

  const BookmarkTab(this.label, this.icon);
  final String label;
  final IconData icon;
}
