import 'package:flutter/material.dart';

import '../../constants/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'app_icon.dart';

class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  static const double _height = 52;
  static const double _radius = 26;

  TextEditingController? _own;
  late final FocusNode _focus = FocusNode()..addListener(_rebuild);

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_rebuild)
      ..dispose();
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focused = _focus.hasFocus;

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [AppColors.darkSurfaceElevated, AppColors.darkSurface]
          : const [Colors.white, AppColors.mintSoft],
    );
    final borderColor = focused
        ? AppColors.primary
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final textColor = isDark ? Colors.white : AppColors.darkText;
    final hintColor = isDark ? Colors.white54 : AppColors.muted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: _height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: borderColor, width: focused ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: focused ? 0.22 : 0.08),
            blurRadius: focused ? 16 : 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.brand,
            ),
            child: const AppIcon(
              AppIcons.search,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: AppColors.primary,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: widget.hint,
                hintMaxLines: 1,
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: hintColor,
                  overflow: TextOverflow.ellipsis,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 16)
                : IconButton(
                    onPressed: _clear,
                    visualDensity: VisualDensity.compact,
                    splashRadius: 18,
                    icon: Icon(Icons.close_rounded, size: 20, color: hintColor),
                  ),
          ),
        ],
      ),
    );
  }
}
