import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../settings/bloc/settings_cubit.dart';

Future<void> showReadingSettingsSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    title: 'Reading Settings',
    builder: (_) => BlocProvider.value(
      value: context.read<SettingsCubit>(),
      child: const _ReadingSettingsBody(),
    ),
  );
}

class _ReadingSettingsBody extends StatelessWidget {
  const _ReadingSettingsBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _slider(
            context,
            'Arabic size',
            s.arabicFontSize,
            20,
            44,
            cubit.setArabicFontSize,
          ),
          _slider(
            context,
            'Translation size',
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
          const SizedBox(height: 8),
          Text('Arabic font', style: QuranAppTextStyles.headingSmall(context)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Amiri Quran', label: Text('Amiri Quran')),
              ButtonSegment(
                value: 'Scheherazade New',
                label: Text('Scheherazade'),
              ),
            ],
            selected: {s.arabicFontFamily},
            onSelectionChanged: (v) => cubit.setArabicFontFamily(v.first),
          ),
          const SizedBox(height: 12),
          Text('Translation', style: QuranAppTextStyles.headingSmall(context)),
          const SizedBox(height: 8),
          SegmentedButton<TranslationLanguageMode>(
            segments: const [
              ButtonSegment(
                value: TranslationLanguageMode.english,
                label: Text('English'),
              ),
              ButtonSegment(
                value: TranslationLanguageMode.bangla,
                label: Text('বাংলা'),
              ),
              ButtonSegment(
                value: TranslationLanguageMode.both,
                label: Text('Both'),
              ),
            ],
            selected: {s.translationMode},
            onSelectionChanged: (v) => cubit.setTranslationMode(v.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show transliteration'),
            value: s.showTransliteration,
            onChanged: cubit.toggleTransliteration,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark reading mode'),
            value: s.themeMode == ThemeMode.dark,
            onChanged: cubit.toggleTheme,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${value.round()}',
          style: QuranAppTextStyles.headingSmall(context),
        ),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
