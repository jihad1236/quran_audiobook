import 'package:flutter/material.dart';

/// Drop-in replacement for [Icon] that also accepts an asset path from
/// `AppIcons`. Pass an [IconData] (Material glyph) or a [String] asset path;
/// colour and size fall back to the ambient [IconTheme] either way.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color})
    : assert(
        icon is IconData || icon is String,
        'icon must be an IconData or an asset path String',
      );

  final Object icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon is IconData) return Icon(icon, size: size, color: color);

    final theme = IconTheme.of(context);
    final resolvedSize = size ?? theme.size ?? 24;
    final resolvedColor = color ?? theme.color;
    // Centre + fixed box: a parent with tight constraints (a nav pill, a
    // circle button) must not stretch the glyph to fill itself.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: Image.asset(
          icon as String,
          color: resolvedColor,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
