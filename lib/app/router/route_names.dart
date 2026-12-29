/// Central list of route paths. Use these constants with `context.push/go`.
abstract final class RouteNames {
  static const splash = '/splash';
  static const onboarding = '/onboarding';

  // Authentication.
  static const login = '/login';
  static const signup = '/login/signup';
  static const forgotPassword = '/login/forgot-password';
  static const resetPassword = '/reset-password';
  static const editProfile = '/edit-profile';

  // Bottom-navigation tabs (StatefulShellRoute branches, in order).
  static const home = '/home';
  static const quran = '/quran';
  static const bookmarks = '/bookmarks';
  static const explore = '/explore';
  static const profile = '/profile';

  // Pushed over the shell.
  static const player = '/player';
  static const search = '/search';
  static const downloads = '/downloads';
  static const memorization = '/memorization';
  static const progress = '/progress';
  static const settings = '/settings';
  static const privacy = '/privacy';
  static const prayer = '/tools/prayer';
  static const zakat = '/tools/zakat';
  static const ramadan = '/tools/ramadan';
  static const qibla = '/tools/qibla';
  static const moon = '/tools/moon';
  static const hadith = '/tools/hadith';
  static const duas = '/tools/duas';
  static const names = '/tools/names';

  /// `/surah/:id` - pass the SurahEntity as `extra`.
  static const surahPattern = '/surah/:id';
  static String surah(int id) => '/surah/$id';
}
