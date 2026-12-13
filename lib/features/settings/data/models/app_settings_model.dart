import '../../domain/entities/app_settings_entity.dart';

class AppSettingsModel extends AppSettingsEntity {
  const AppSettingsModel({
    super.themeMode,
    super.arabicFontSize,
    super.translationFontSize,
    super.arabicFontFamily,
    super.translationMode,
    super.showTransliteration,
    super.cardSpacing,
    super.audioQuality,
    super.dailyReminderEnabled,
    super.downloadOverWifiOnly,
  });

  factory AppSettingsModel.fromEntity(AppSettingsEntity e) => AppSettingsModel(
    themeMode: e.themeMode,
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

  /// Tolerant: missing/unknown fields fall back to the defaults.
  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    const d = AppSettingsEntity();
    T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    return AppSettingsModel(
      themeMode: enumByName(
        AppThemeMode.values,
        json['themeMode'],
        d.themeMode,
      ),
      arabicFontSize:
          (json['arabicFontSize'] as num?)?.toDouble() ?? d.arabicFontSize,
      translationFontSize:
          (json['translationFontSize'] as num?)?.toDouble() ??
          d.translationFontSize,
      arabicFontFamily:
          json['arabicFontFamily'] as String? ?? d.arabicFontFamily,
      translationMode: enumByName(
        TranslationLanguageMode.values,
        json['translationMode'],
        d.translationMode,
      ),
      showTransliteration:
          json['showTransliteration'] as bool? ?? d.showTransliteration,
      cardSpacing: (json['cardSpacing'] as num?)?.toDouble() ?? d.cardSpacing,
      audioQuality: json['audioQuality'] as String? ?? d.audioQuality,
      dailyReminderEnabled:
          json['dailyReminderEnabled'] as bool? ?? d.dailyReminderEnabled,
      downloadOverWifiOnly:
          json['downloadOverWifiOnly'] as bool? ?? d.downloadOverWifiOnly,
    );
  }

  /// Plain entity (so equality does not depend on the model subtype).
  AppSettingsEntity toEntity() => AppSettingsEntity(
    themeMode: themeMode,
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

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.name,
    'arabicFontSize': arabicFontSize,
    'translationFontSize': translationFontSize,
    'arabicFontFamily': arabicFontFamily,
    'translationMode': translationMode.name,
    'showTransliteration': showTransliteration,
    'cardSpacing': cardSpacing,
    'audioQuality': audioQuality,
    'dailyReminderEnabled': dailyReminderEnabled,
    'downloadOverWifiOnly': downloadOverWifiOnly,
  };
}
