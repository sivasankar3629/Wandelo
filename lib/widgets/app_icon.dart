import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// An SVG from `assets/icons`, exported from the Figma file.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.height,
    this.color,
  });

  final String name;
  final double size;

  /// For artwork that isn't square.
  final double? height;

  /// Null keeps the colours from the file.
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$name.svg',
    width: size,
    height: height ?? size,
    colorFilter: switch (color) {
      final c? => ColorFilter.mode(c, BlendMode.srcIn),
      null => null,
    },
  );
}

/// Icon with a 48px touch target.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 24,
    this.color,
  });

  final String icon;
  final String label;
  final VoidCallback onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    padding: EdgeInsets.zero,
    icon: AppIcon(icon, size: size, color: color),
  );
}
