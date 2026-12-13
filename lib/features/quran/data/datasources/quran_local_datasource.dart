import '../models/ayat_model.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';
import 'quran_bundled_data.dart';

/// Offline fallback backed by content bundled in the app.
abstract interface class QuranLocalDataSource {
  List<SurahModel> surahs();
  List<AyatModel> ayatsForSurah(int surahId);
  List<ReciterModel> reciters();
  List<AyatModel> searchAyats(String query);
}

class QuranLocalDataSourceImpl implements QuranLocalDataSource {
  const QuranLocalDataSourceImpl();

  @override
  List<SurahModel> surahs() => QuranBundledData.surahs;

  @override
  List<AyatModel> ayatsForSurah(int surahId) =>
      QuranBundledData.ayatsForSurah(surahId);

  @override
  List<ReciterModel> reciters() => QuranBundledData.reciters;

  @override
  List<AyatModel> searchAyats(String query) {
    final normalized = query.toLowerCase();
    final results = <AyatModel>[];
    for (final surah in QuranBundledData.surahs) {
      for (final ayat in QuranBundledData.ayatsForSurah(surah.id)) {
        final match =
            ayat.arabicText.contains(query) ||
            ayat.englishTranslation.toLowerCase().contains(normalized) ||
            ayat.banglaTranslation.toLowerCase().contains(normalized) ||
            ayat.transliteration.toLowerCase().contains(normalized) ||
            surah.nameEnglish.toLowerCase().contains(normalized) ||
            '${surah.id}:${ayat.ayatNumber}' == normalized;
        if (match) results.add(ayat);
      }
    }
    return results;
  }
}
