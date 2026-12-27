import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// SVG icon that follows the surrounding IconTheme (so it works inside IconButton, ListTile, etc.).
class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size, this.color});

  final String asset;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = (color ?? theme.color ?? Theme.of(context).colorScheme.onSurface)
        .withValues(alpha: (color ?? theme.color)?.a ?? 1);
    return SvgPicture.asset(
      asset,
      width: s,
      height: s,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}
