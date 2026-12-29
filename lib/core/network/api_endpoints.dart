import '../../app/config/app_config.dart';

/// UmmahAPI endpoint paths (https://ummahapi.com/api/docs). The base URL lives
/// in `AppConfig`. Hadith endpoints are absolute URLs on our own server.
class ApiEndpoints {
  ApiEndpoints._();

  // Quran
  static const String surahs = '/quran/surahs';
  static String surah(int n) => '/quran/surah/$n';
  static String ayah(int s, int a) => '/quran/surah/$s/ayah/$a';
  static const String randomAyah = '/quran/random';
  static const String search = '/quran/search';
  static const String reciters = '/quran/reciters';
  static String surahAudio(int s) => '/quran/audio/$s';
  static String ayahAudio(int s, int a) => '/quran/audio/$s/$a';
  static String words(int s, int a) => '/quran/words/$s/$a';
  static String mutashabihat(int s, int a) => '/quran/mutashabihat/$s/$a';
  static const String mutashabihatRandom = '/quran/mutashabihat/random';

  // Tafsir
  static const String tafsirList = '/tafsir';
  static String tafsirAyah(String key, int s, int a) =>
      '/tafsir/$key/surah/$s/ayah/$a';

  // Hadith (own server, see API.md)
  static const String _hadith = '${AppConfig.hadithBaseUrl}/api/hadith';
  static const String hadithCollections = '$_hadith/collections';
  static const String hadithRandom = '$_hadith/random';
  static const String hadithSearch = '$_hadith/search';
  static String hadithCollection(String key) => '$_hadith/$key';
  static String hadithByNumber(String key, String number) =>
      '$_hadith/$key/$number';

  // Duas & names
  static const String duaCategories = '/duas/categories';
  static const String duaRandom = '/duas/random';
  static const String duaSearch = '/duas/search';
  static String duaCategory(String id) => '/duas/category/$id';
  static const String asma = '/asma-ul-husna';
  static String asmaDaily(int day) => '/asma-ul-husna/daily/$day';
  static const String asmaSearch = '/asma-ul-husna/search';

  // Prayer, qibla, calendar, moon
  static const String prayerTimes = '/prayer-times';
  static const String prayerTimesMonth = '/prayer-times/month';
  static const String prayerMethods = '/prayer-times/methods';
  static const String qibla = '/qibla';
  static const String todayHijri = '/today-hijri';
  static const String islamicEvents = '/islamic-events';
  static const String moon = '/moon';
  static String ramadan(int year) => '/ramadan/$year';

  // Zakat
  static const String zakatNisab = '/zakat/nisab';
  static const String zakatCalculate = '/zakat/calculate';
  static const String zakatAgriculture = '/zakat/agriculture';
}
