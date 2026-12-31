import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// A screen that opens with a [Band]. The band's colour also fills the area
/// behind the status bar, and stays there while the page scrolls.
class BandScaffold extends StatelessWidget {
  const BandScaffold({
    super.key,
    required this.color,
    required this.body,
    this.bottomBar,
  });

  final Color color;
  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        bottomNavigationBar: bottomBar,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: color,
              child: SizedBox(height: MediaQuery.paddingOf(context).top),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width block of colour that opens a screen.
class Band extends StatelessWidget {
  const Band({
    super.key,
    required this.color,
    required this.child,
    this.art,
    this.padding = const EdgeInsets.only(top: 14, bottom: 24),
  });

  final Color color;
  final Widget child;

  /// Oversized shape behind the text. Position it with [Positioned].
  final Positioned? art;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ColoredBox(
      color: color,
      child: Stack(
        children: [
          ?art,
          Padding(
            padding:
                padding + EdgeInsets.symmetric(horizontal: pageMargin(context)),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ],
      ),
    ),
  );
}

/// The logo's ridgeline, drawn large behind the green bands.
Positioned ridgeArt({required double left, required double top}) => Positioned(
  left: left,
  top: top,
  child: const ExcludeSemantics(
    child: Opacity(
      opacity: 0.13,
      child: AppIcon('ridge', size: 460, height: 178),
    ),
  ),
);

/// Round 48px button for use on a [Band].
class BandButton extends StatelessWidget {
  const BandButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onDeep = false,
  });

  final String icon;
  final String label;
  final VoidCallback onPressed;
  final bool onDeep;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      backgroundColor: onDeep
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.white,
    ),
    icon: AppIcon(
      icon,
      size: 22,
      color: onDeep ? Colors.white : AppColors.deep,
    ),
  );
}
