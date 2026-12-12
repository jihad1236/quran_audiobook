import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';

/// White rounded card used across the Islamic-tools screens.
class ToolCard extends StatelessWidget {
  const ToolCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 12),
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: QuranAppColors.lightBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

TextStyle arabicStyle(BuildContext context, {double size = 24}) =>
    QuranAppTextStyles.arabicQuran(
      fontSize: size,
      color: Theme.of(context).colorScheme.onSurface,
    ).copyWith(height: 1.9);

Widget sectionTitle(BuildContext context, String t) => Padding(
  padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
  child: Text(t, style: QuranAppTextStyles.headingMedium(context)),
);

Widget pageHeader(BuildContext context, String title, String subtitle) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: QuranAppTextStyles.headingLarge(context)),
          Text(subtitle, style: QuranAppTextStyles.caption(context)),
        ],
      ),
    );

/// Search box with debounce-free submit.
class SubmitSearch extends StatelessWidget {
  const SubmitSearch({
    super.key,
    required this.hint,
    required this.onSubmit,
    this.controller,
  });
  final String hint;
  final ValueChanged<String> onSubmit;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmit,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
