import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TranslationLanguageMode { english, bangla, both }

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.light,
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

  final ThemeMode themeMode;
  final double arabicFontSize;
  final double translationFontSize;
  final String arabicFontFamily;
  final TranslationLanguageMode translationMode;
  final bool showTransliteration;
  final double cardSpacing;
  final String audioQuality;
  final bool dailyReminderEnabled;
  final bool downloadOverWifiOnly;

  bool get showEnglish =>
      translationMode == TranslationLanguageMode.english ||
      translationMode == TranslationLanguageMode.both;

  bool get showBangla =>
      translationMode == TranslationLanguageMode.bangla ||
      translationMode == TranslationLanguageMode.both;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? arabicFontSize,
    double? translationFontSize,
    String? arabicFontFamily,
    TranslationLanguageMode? translationMode,
    bool? showTransliteration,
    double? cardSpacing,
    String? audioQuality,
    bool? dailyReminderEnabled,
    bool? downloadOverWifiOnly,
  }) => SettingsState(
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

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());

  void toggleTheme(bool isDark) => emit(
    state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light),
  );

  void setArabicFontSize(double size) =>
      emit(state.copyWith(arabicFontSize: size));

  void setTranslationFontSize(double size) =>
      emit(state.copyWith(translationFontSize: size));

  void setArabicFontFamily(String family) =>
      emit(state.copyWith(arabicFontFamily: family));

  void setTranslationMode(TranslationLanguageMode mode) =>
      emit(state.copyWith(translationMode: mode));

  void toggleTransliteration(bool value) =>
      emit(state.copyWith(showTransliteration: value));

  void setCardSpacing(double spacing) =>
      emit(state.copyWith(cardSpacing: spacing));

  void setAudioQuality(String quality) =>
      emit(state.copyWith(audioQuality: quality));

  void toggleDailyReminder(bool value) =>
      emit(state.copyWith(dailyReminderEnabled: value));

  void toggleWifiOnly(bool value) =>
      emit(state.copyWith(downloadOverWifiOnly: value));
}
