import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/usecases/get_settings.dart';
import '../../domain/usecases/save_settings.dart';

export '../../domain/entities/app_settings_entity.dart'
    show TranslationLanguageMode;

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

  factory SettingsState.fromEntity(AppSettingsEntity e) => SettingsState(
    themeMode: switch (e.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    },
    arabicFontSize: e.arabicFontSize,
    translationFontSize: e.translationFontSize,
    arabicFontFamily: e.arabicFontFamily,
    translationMode: e.translationMode,
    showTransliteration: e.showTransliteration,
    cardSpacing: e.cardSpacing,
    audioQuality: e.audioQuality,
    dailyReminderEnabled: e.dailyReminderEnabled,
    downloadOverWifiOnly: e.downloadOverWifiOnly,
  );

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

  AppSettingsEntity toEntity() => AppSettingsEntity(
    themeMode: switch (themeMode) {
      ThemeMode.system => AppThemeMode.system,
      ThemeMode.light => AppThemeMode.light,
      ThemeMode.dark => AppThemeMode.dark,
    },
    arabicFontSize: arabicFontSize,
    translationFontSize: translationFontSize,
    arabicFontFamily: arabicFontFamily,
    translationMode: translationMode,
    showTransliteration: showTransliteration,
    cardSpacing: cardSpacing,
    audioQuality: audioQuality,
    dailyReminderEnabled: dailyReminderEnabled,
    downloadOverWifiOnly: downloadOverWifiOnly,
  );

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
  SettingsCubit({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
    this.debounce = const Duration(milliseconds: 300),
  }) : _get = getSettings,
       _save = saveSettings,
       super(_load(getSettings));

  static SettingsState _load(GetSettings getSettings) => getSettings().fold(
    (_) => const SettingsState(),
    SettingsState.fromEntity,
  );

  /// Reads storage again after the account changed.
  void reload() {
    _timer?.cancel();
    _dirty = false;
    emit(_load(_get));
  }

  final GetSettings _get;

  final SaveSettings _save;
  final Duration debounce;
  Timer? _timer;
  bool _dirty = false;

  void toggleTheme(bool isDark) => _update(
    state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light),
  );

  void setArabicFontSize(double size) =>
      _update(state.copyWith(arabicFontSize: size), debounced: true);

  void setTranslationFontSize(double size) =>
      _update(state.copyWith(translationFontSize: size), debounced: true);

  void setArabicFontFamily(String family) =>
      _update(state.copyWith(arabicFontFamily: family));

  void setTranslationMode(TranslationLanguageMode mode) =>
      _update(state.copyWith(translationMode: mode));

  void toggleTransliteration(bool value) =>
      _update(state.copyWith(showTransliteration: value));

  void setCardSpacing(double spacing) =>
      _update(state.copyWith(cardSpacing: spacing), debounced: true);

  void setAudioQuality(String quality) =>
      _update(state.copyWith(audioQuality: quality));

  void toggleDailyReminder(bool value) =>
      _update(state.copyWith(dailyReminderEnabled: value));

  void toggleWifiOnly(bool value) =>
      _update(state.copyWith(downloadOverWifiOnly: value));

  void _update(SettingsState next, {bool debounced = false}) {
    if (next == state) return;
    emit(next);
    _dirty = true;
    _timer?.cancel();
    if (debounced) {
      _timer = Timer(debounce, _flush);
    } else {
      _flush();
    }
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;
    if (!_dirty) return;
    _dirty = false;
    unawaited(_save(state.toEntity()));
  }

  @override
  Future<void> close() {
    _flush();
    return super.close();
  }
}
