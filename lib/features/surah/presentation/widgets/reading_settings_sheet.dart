import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../settings/presentation/bloc/settings_cubit.dart';

Future<void> showReadingSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: AppDimensions.readingMaxWidth),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (_) => BlocProvider.value(
      value: context.read<SettingsCubit>(),
      child: const SafeArea(child: _ReadingSettingsBody()),
    ),
  );
}

class _ReadingSettingsBody extends StatelessWidget {
  const _ReadingSettingsBody();

  static const _fonts = [
    ('Amiri', 'Amiri Quran'),
    ('Scheherazade', 'Scheherazade New'),
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.softGold : AppColors.primaryDark;
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reading settings',
                        style: AppTextStyles.headingMedium(
                          context,
                        ).copyWith(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Applies to every surah',
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    const d = SettingsState();
                    cubit
                      ..setArabicFontSize(d.arabicFontSize)
                      ..setTranslationFontSize(d.translationFontSize)
                      ..setArabicFontFamily(d.arabicFontFamily)
                      ..setTranslationMode(d.translationMode)
                      ..toggleTransliteration(d.showTransliteration)
                      ..setCardSpacing(d.cardSpacing);
                  },
                  child: Text(
                    'Reset',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.glass : AppColors.mintSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      'ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ',
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.arabicQuran(
                        fontSize: s.arabicFontSize,
                        fontFamily: s.arabicFontFamily,
                        color: isDark ? Colors.white : AppColors.darkText,
                      ),
                    ),
                  ),
                  if (s.showTransliteration) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Dhalika l-kitabu la rayba feeh.',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: s.translationFontSize,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'This is the Book about which there is no doubt.',
                    style: TextStyle(
                      fontSize: s.translationFontSize,
                      color: isDark ? Colors.white70 : AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _slider(
              context,
              'Arabic font size',
              s.arabicFontSize,
              20,
              44,
              cubit.setArabicFontSize,
            ),
            _slider(
              context,
              'Translation font size',
              s.translationFontSize,
              12,
              24,
              cubit.setTranslationFontSize,
            ),
            _slider(
              context,
              'Card spacing',
              s.cardSpacing,
              4,
              28,
              cubit.setCardSpacing,
            ),
            const SizedBox(height: 4),
            Text('Arabic font', style: AppTextStyles.headingSmall(context)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final f in _fonts)
                  _Pill(
                    label: f.$1,
                    selected: s.arabicFontFamily == f.$2,
                    onTap: () => cubit.setArabicFontFamily(f.$2),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Translation', style: AppTextStyles.headingSmall(context)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.glass : AppColors.mint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  for (final m in const [
                    ('English', TranslationLanguageMode.english),
                    ('বাংলা', TranslationLanguageMode.bangla),
                    ('Both', TranslationLanguageMode.both),
                  ])
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => cubit.setTranslationMode(m.$2),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: s.translationMode == m.$2
                                ? (isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            m.$1,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: s.translationMode == m.$2
                                  ? (isDark ? Colors.white : accent)
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _toggle(
              context,
              'Show transliteration',
              'Latin letters under each ayah',
              s.showTransliteration,
              cubit.toggleTransliteration,
            ),
            const SizedBox(height: 10),
            _toggle(
              context,
              'Dark reading mode',
              'Easier on the eyes at night',
              s.themeMode == ThemeMode.dark,
              cubit.toggleTheme,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Text(
                  'Save settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.glass : AppColors.mintSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.headingSmall(context)),
                Text(subtitle, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _slider(
    BuildContext context,
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: AppTextStyles.headingSmall(context)),
            ),
            Text(
              '${value.round()} px',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.softGold : AppColors.primaryDark,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: isDark
                ? AppColors.glass
                : const Color(0xFFE5E7EB),
            thumbColor: AppColors.primary,
            trackHeight: 6,
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.brand : null,
          color: selected ? null : (isDark ? AppColors.glass : AppColors.paper),
          borderRadius: BorderRadius.circular(30),
          border: selected
              ? null
              : Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: selected
                ? Colors.white
                : (isDark ? Colors.white : AppColors.slate),
          ),
        ),
      ),
    );
  }
}
