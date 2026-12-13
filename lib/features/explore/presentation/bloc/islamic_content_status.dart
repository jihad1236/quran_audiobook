/// Explicit load state shared by the hadith / dua / names cubits.
enum ContentStatus { loading, success, empty, error }

/// Debounce applied to as-you-type search.
const Duration kSearchDebounce = Duration(milliseconds: 400);
