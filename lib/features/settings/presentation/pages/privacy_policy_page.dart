import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';

/// Keep this text in step with what the app actually collects and sends.
const _sections = <(IconData, String, String)>[
  (
    Icons.person_outline_rounded,
    'Account information',
    'You can use the app as a guest. If you create an account we store your '
        'email address, username, sign-in method and, for Google sign-in, your '
        'profile photo link. Passwords are handled by Firebase Authentication '
        'and are never stored by the app.',
  ),
  (
    Icons.bookmark_border_rounded,
    'Your activity',
    'When you are signed in, your bookmarks, memorization progress, goals, '
        'listening and reading history, favorites and preferences are saved to '
        'your account so they follow you between devices. As a guest they stay '
        'on your device.',
  ),
  (
    Icons.location_on_outlined,
    'Location',
    'With your permission, your approximate location and timezone are used for '
        'prayer times, azan and qibla direction. They are sent to our content '
        'provider to calculate these and kept on your device. They are not '
        'saved to your account.',
  ),
  (
    Icons.cloud_outlined,
    'Third-party services',
    'We use Google Firebase for sign-in and data storage, Google Sign-In, and '
        'UmmahAPI (ummahapi.com) for Quran, audio and prayer content, and our '
        'own server (hosted on Vercel) for hadith, including your hadith '
        'searches. These '
        'providers receive technical data such as your IP address when the app '
        'connects to them.',
  ),
  (
    Icons.shield_outlined,
    'How we use your data',
    'Your data is used only to run the app features. We do not sell it and the '
        'app does not show ads.',
  ),
  (
    Icons.delete_outline_rounded,
    'Deleting your data',
    'You can delete your account at any time from Profile or Settings. This '
        'permanently removes your account and the data saved to it.',
  ),
  (
    Icons.mail_outline_rounded,
    'Changes and contact',
    'We may update this policy and will change the date above when we do. For '
        'questions, use the developer contact on the app store listing.',
  ),
];

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
              children: [
                Row(
                  children: [
                    const BackButton(),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Privacy Policy',
                          style: AppTextStyles.headingLarge(context)
                              .copyWith(fontSize: 24),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _Intro(),
                for (final (icon, title, body) in _sections)
                  _Section(icon: icon, title: title, body: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: AppGradients.hero,
      borderRadius: BorderRadius.circular(24),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.verified_user_outlined, color: Colors.white, size: 32),
        SizedBox(height: 12),
        Text(
          'Your privacy matters',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'How Quran Audiobook handles your information.\n'
          'Last updated: 29 December 2026',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.glass : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: isDark ? AppColors.softGold : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: AppTextStyles.headingSmall(context)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: AppTextStyles.body(context).copyWith(
              height: 1.6,
              color: isDark ? Colors.white70 : AppColors.slate,
            ),
          ),
        ],
      ),
    );
  }
}
