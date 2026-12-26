/// Keys used with [LocalStorage]. One constant per persisted document.
abstract final class StorageKeys {
  static const settings = 'settings_v1';
  static const bookmarks = 'bookmarks_v1';
  static const goals = 'goals_v1';
  static const memorization = 'memorization_v1';
  static const onboardingDone = 'onboarding_done_v1';
  static const favoriteSurahs = 'favorite_surahs_v1';
  static const recentSurahs = 'recent_surahs_v1';
  static const player = 'player_v1';
  static const reminderShown = 'reminder_shown_v1';
  static const azan = 'azan_v1';
  static const location = 'device_location_v1';

  static const quranCacheSurahs = 'quran_surahs';
  static const quranCacheAyats = 'quran_ayats';
  static const quranCacheReciters = 'quran_reciters';
  static const quranCacheAudioUrls = 'quran_audio_urls';
  static const quranCacheMeta = 'quran_meta';
}
