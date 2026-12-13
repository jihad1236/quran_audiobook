import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

enum TranslationLanguageMode { english, bangla, both }

class AppSettingsEntity extends Equatable {
  const AppSettingsEntity({
    this.themeMode = AppThemeMode.light,
    this.arabicFontSize = 28,
    this.translationFontSize = 15,
    this.arabicFontFamily = 'Amiri Quran',
    this.translationMode = TranslationLanguageMode.both,
    this.showTransliteration = true,
    this.cardSpacing = 12,
    this.audioQuality = 'High (192 kbps)',
    this.dailyReminderEnabled = true,
    this.downloadOverWifiOnly = true,
  });

  final AppThemeMode themeMode;
  final double arabicFontSize;
  final double translationFontSize;
  final String arabicFontFamily;
  final TranslationLanguageMode translationMode;
  final bool showTransliteration;
  final double cardSpacing;
  final String audioQuality;
  final bool dailyReminderEnabled;
  final bool downloadOverWifiOnly;

  AppSettingsEntity copyWith({
    AppThemeMode? themeMode,
    double? arabicFontSize,
    double? translationFontSize,
    String? arabicFontFamily,
    TranslationLanguageMode? translationMode,
    bool? showTransliteration,
    double? cardSpacing,
    String? audioQuality,
    bool? dailyReminderEnabled,
    bool? downloadOverWifiOnly,
  }) => AppSettingsEntity(
    themeMode: themeMode ?? this.themeMode,
    arabicFontSize: arabicFontSize ?? this.arabicFontSize,
    translationFontSize: translationFontSize ?? this.translationFontSize,
    arabicFontFamily: arabicFontFamily ?? this.arabicFontFamily,
    translationMode: translationMode ?? this.translationMode,
    showTransliteration: showTransliteration ?? this.showTransliteration,
    cardSpacing: cardSpacing ?? this.cardSpacing,
    audioQuality: audioQuality ?? this.audioQuality,
    dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
    downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
  );

  @override
  List<Object?> get props => [
    themeMode,
    arabicFontSize,
    translationFontSize,
    arabicFontFamily,
    translationMode,
    showTransliteration,
    cardSpacing,
    audioQuality,
    dailyReminderEnabled,
    downloadOverWifiOnly,
  ];
}
