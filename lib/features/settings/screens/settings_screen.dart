import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../downloads/screens/downloads_screen.dart';
import '../../surah/widgets/reading_settings_sheet.dart';
import '../bloc/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _switches(BuildContext context, String title, List<_Sw> rows) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, s) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: QuranAppTextStyles.headingMedium(context)),
              for (final r in rows)
                SwitchListTile(
                  title: Text(r.label),
                  value: r.value(s),
                  onChanged: (v) => r.set(context.read<SettingsCubit>(), v),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final s = context.watch<SettingsCubit>().state;
    final items = <_Item>[
      _Item(
        Icons.palette_rounded,
        'Appearance',
        'Theme, color & display',
        () => _switches(context, 'Appearance', [
          _Sw(
            'Dark theme',
            (s) => s.themeMode == ThemeMode.dark,
            (c, v) => c.toggleTheme(v),
          ),
        ]),
      ),
      _Item(
        Icons.volume_up_rounded,
        'Audio Settings',
        'Playback, speed & quality',
        () => cubit.setAudioQuality(
          s.audioQuality.startsWith('High')
              ? 'Standard (64 kbps)'
              : 'High (192 kbps)',
        ),
        trailingText: s.audioQuality,
      ),
      _Item(
        Icons.language_rounded,
        'Language',
        'Arabic, English, Bangla',
        () => showReadingSettingsSheet(context),
      ),
      _Item(
        Icons.notifications_rounded,
        'Notifications',
        'Reminders & alerts',
        () => _switches(context, 'Notifications', [
          _Sw(
            'Daily reminder',
            (s) => s.dailyReminderEnabled,
            (c, v) => c.toggleDailyReminder(v),
          ),
        ]),
      ),
      _Item(
        Icons.download_for_offline_rounded,
        'Download Settings',
        'Storage & offline mode',
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DownloadsScreen()),
        ),
      ),
      _Item(
        Icons.shield_rounded,
        'Privacy & Security',
        'Data & permissions',
        () => _switches(context, 'Privacy & Security', [
          _Sw(
            'Download over Wi-Fi only',
            (s) => s.downloadOverWifiOnly,
            (c, v) => c.toggleWifiOnly(v),
          ),
        ]),
      ),
      _Item(Icons.info_rounded, 'About App', 'Version 1.0.0', () {
        showAboutDialog(
          context: context,
          applicationName: 'Al-Quran AudioBook',
          applicationVersion: '1.0.0',
        );
      }),
      _Item(Icons.help_rounded, 'Help & Support', 'FAQs and contact', () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Support is not available yet.')),
        );
      }),
    ];
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: QuranAppTextStyles.headingLarge(context)
                            .copyWith(fontSize: 28),
                      ),
                      Text(
                        'Customize your experience',
                        style: QuranAppTextStyles.caption(context)
                            .copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.notifications_none_rounded,
                  color: QuranAppColors.primary,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final it in items)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: QuranAppColors.lightBorder),
                ),
                child: ListTile(
                  onTap: it.onTap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  leading: Icon(
                    it.icon,
                    color: QuranAppColors.primary,
                    size: 30,
                  ),
                  title: Text(
                    it.title,
                    style: QuranAppTextStyles.headingSmall(context)
                        .copyWith(fontSize: 17),
                  ),
                  subtitle: Text(
                    it.subtitle,
                    style: QuranAppTextStyles.caption(context)
                        .copyWith(fontSize: 14),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (it.trailingText != null)
                        Text(
                          it.trailingText!.split(' ').first,
                          style: QuranAppTextStyles.caption(context),
                        ),
                      const Icon(Icons.chevron_right_rounded, size: 28),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Material(
              color: QuranAppColors.mint,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: QuranAppColors.primaryDark,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Log Out',
                        style: TextStyle(
                          color: QuranAppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item {
  const _Item(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap, {
    this.trailingText,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailingText;
}

class _Sw {
  const _Sw(this.label, this.value, this.set);
  final String label;
  final bool Function(SettingsState) value;
  final void Function(SettingsCubit, bool) set;
}
