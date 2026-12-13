import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../surah/presentation/widgets/reading_settings_sheet.dart';
import '../bloc/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: AppDimensions.readingMaxWidth,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: const [
                _Header(),
                SizedBox(height: 22),
                _AccountCard(),
                _Label('APPEARANCE'),
                _AppearanceSection(),
                _Label('READING'),
                _ReadingSection(),
                _Label('AUDIO & DOWNLOADS'),
                _AudioSection(),
                _Label('REMINDERS'),
                _RemindersSection(),
                _Label('ABOUT'),
                _AboutSection(),
                SizedBox(height: 28),
                _Footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _goBack(BuildContext context) {
  if (context.canPop()) context.pop();
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _CircleBack(onTap: () => _goBack(context)),
      const SizedBox(width: 16),
      Semantics(
        header: true,
        child: Text(
          'Settings',
          style: AppTextStyles.headingLarge(context).copyWith(fontSize: 24),
        ),
      ),
    ],
  );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Center(
    child: Text('Tilawa · v1.0.0', style: AppTextStyles.caption(context)),
  );
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) => _Panel(
    padding: const EdgeInsets.all(20),
    child: BlocSelector<SettingsCubit, SettingsState, bool>(
      selector: (s) => s.themeMode == ThemeMode.dark,
      builder: (context, dark) => _ThemeSegment(
        dark: dark,
        onChanged: context.read<SettingsCubit>().toggleTheme,
      ),
    ),
  );
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection();

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      children: [
        BlocSelector<SettingsCubit, SettingsState, String>(
          selector: (s) => s.arabicFontFamily,
          builder: (context, family) => _Row(
            'Arabic font',
            value: family,
            onTap: () => showReadingSettingsSheet(context),
          ),
        ),
        BlocSelector<SettingsCubit, SettingsState, TranslationLanguageMode>(
          selector: (s) => s.translationMode,
          builder: (context, mode) => _Row(
            'Translation',
            value: _translationLabel(mode),
            onTap: () => showReadingSettingsSheet(context),
          ),
        ),
        BlocSelector<SettingsCubit, SettingsState, bool>(
          selector: (s) => s.showTransliteration,
          builder: (context, on) => _Row(
            'Show transliteration',
            switchValue: on,
            onSwitch: context.read<SettingsCubit>().toggleTransliteration,
            last: true,
          ),
        ),
      ],
    ),
  );

  static String _translationLabel(TranslationLanguageMode m) => switch (m) {
    TranslationLanguageMode.english => 'English',
    TranslationLanguageMode.bangla => 'Bangla',
    TranslationLanguageMode.both => 'English + Bangla',
  };
}

class _AudioSection extends StatelessWidget {
  const _AudioSection();

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      children: [
        BlocSelector<SettingsCubit, SettingsState, String>(
          selector: (s) => s.audioQuality,
          builder: (context, quality) => _Row(
            'Audio quality',
            value: quality.split(' ').first,
            onTap: () => context.read<SettingsCubit>().setAudioQuality(
              quality.startsWith('High')
                  ? 'Standard (64 kbps)'
                  : 'High (192 kbps)',
            ),
          ),
        ),
        _Row('Downloads', onTap: () => context.push(RouteNames.downloads)),
        BlocSelector<SettingsCubit, SettingsState, bool>(
          selector: (s) => s.downloadOverWifiOnly,
          builder: (context, on) => _Row(
            'Download over Wi-Fi only',
            switchValue: on,
            onSwitch: context.read<SettingsCubit>().toggleWifiOnly,
            last: true,
          ),
        ),
      ],
    ),
  );
}

class _RemindersSection extends StatelessWidget {
  const _RemindersSection();

  @override
  Widget build(BuildContext context) => _Panel(
    child: BlocSelector<SettingsCubit, SettingsState, bool>(
      selector: (s) => s.dailyReminderEnabled,
      builder: (context, on) => _Row(
        'Daily reading reminder',
        switchValue: on,
        onSwitch: context.read<SettingsCubit>().toggleDailyReminder,
        last: true,
      ),
    ),
  );
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      children: [
        _Row(
          'About Tilawa',
          value: 'v1.0.0',
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Tilawa',
            applicationVersion: '1.0.0',
          ),
        ),
        _Row(
          'Help & Support',
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Support is not available yet.')),
          ),
        ),
        _Row('Log out', onTap: () => context.go(RouteNames.home), last: true),
      ],
    ),
  );
}

class _CircleBack extends StatelessWidget {
  const _CircleBack({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : Colors.white,
      shape: const CircleBorder(),
      elevation: isDark ? 0 : 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.15),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: AppGradients.hero,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.25),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _goBack(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.glass,
                  border: Border.all(color: Colors.white38, width: 2),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Muslim User',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Edit profile',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 26, 0, 12),
    child: Text(
      text,
      style: AppTextStyles.caption(
        context,
      ).copyWith(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.4),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.glass : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: child,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.title, {
    this.value,
    this.onTap,
    this.switchValue,
    this.onSwitch,
    this.last = false,
  });
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSwitch = switchValue != null;
    return InkWell(
      onTap: isSwitch ? () => onSwitch?.call(!switchValue!) : onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body(context).copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.darkText,
                ),
              ),
            ),
            if (value != null) ...[
              Text(
                value!,
                style: AppTextStyles.body(context).copyWith(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : AppColors.slate,
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (isSwitch)
              Switch(
                value: switchValue!,
                onChanged: onSwitch,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: isDark ? Colors.white70 : AppColors.slate,
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeSegment extends StatelessWidget {
  const _ThemeSegment({required this.dark, required this.onChanged});
  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget seg(String label, bool selected, bool toDark) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(toDark),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? AppColors.primary : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected
                  ? (isDark ? Colors.white : AppColors.darkText)
                  : AppColors.primary,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.glass : AppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [seg('Light', !dark, false), seg('Dark', dark, true)],
      ),
    );
  }
}
