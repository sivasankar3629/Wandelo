import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// Colour tokens. Greens and neutrals come from the Figma file.
abstract final class AppColors {
  static const background = Color(0xFFF8F7F4);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF1B573E);

  /// Header bands and the main action.
  static const deep = Color(0xFF0E3F2D);
  static const onDeep = Color(0xFFD5E6DB);
  static const sun = Color(0xFFFFCF4A);
  static const star = Color(0xFFE0A100);

  /// Parts of a day's cost.
  static const barBed = Color(0xFF2F8A5F);
  static const barMeals = Color(0xFFE8793A);
  static const barRide = Color(0xFF4A8AD4);

  /// Unfilled part of bars and switches.
  static const track = Color(0xFFE9E7DD);
  static const line = Color(0xFFE6E4DA);
  static const text = Color(0xFF111719);
  static const textSoft = Color(0xFF3B4142);

  /// Figma's "Grey 1" is #6D7776, which is 4.3:1 on the background. This is
  /// one step darker so small text passes the 4.5:1 AA contrast minimum.
  static const textMuted = Color(0xFF626C6B);
  static const border = Color(0xFFDEDFD6);
  static const cardBorder = Color(0xFFECEBE2);
  static const link = Color(0xFF4374CE);
  static const tint = Color(0xFFE6EEE2);
  static const onTint = Color(0xFF234435);
}

/// Horizontal page margin on phones.
const double kPageMargin = 22;

/// Page margin that also keeps content readable on tablets and the web, while
/// colour bands still reach the edges.
double pageMargin(BuildContext context) =>
    math.max(kPageMargin, (MediaQuery.sizeOf(context).width - 560) / 2);

/// Each kind of post has its own colour, so lists can be scanned at a glance.
extension CategoryColors on DiscoveryCategory {
  /// Dark enough for text on [tint] and on the page background.
  Color get color => switch (this) {
    DiscoveryCategory.stay => const Color(0xFF17573D),
    DiscoveryCategory.food => const Color(0xFFA83E0C),
    DiscoveryCategory.vehicle => const Color(0xFF1C579C),
    DiscoveryCategory.camping => const Color(0xFF623F9C),
    DiscoveryCategory.place => const Color(0xFFA32450),
    DiscoveryCategory.tip => const Color(0xFF6B4C00),
  };

  Color get tint => switch (this) {
    DiscoveryCategory.stay => const Color(0xFFD9EBDC),
    DiscoveryCategory.food => const Color(0xFFFFE0CC),
    DiscoveryCategory.vehicle => const Color(0xFFD8E7F9),
    DiscoveryCategory.camping => const Color(0xFFE8DFF7),
    DiscoveryCategory.place => const Color(0xFFFBDBE5),
    DiscoveryCategory.tip => const Color(0xFFFFEAA6),
  };
}

abstract final class AppText {
  static const _family = 'Inter';

  static const _headings = 'Anek Latin';

  static const hero = TextStyle(
    fontFamily: _headings,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 42,
    height: 42 / 42,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.text,
  );
  static const display = TextStyle(
    fontFamily: _headings,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 38,
    height: 38 / 38,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.text,
  );
  static const section = TextStyle(
    fontFamily: _headings,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 22,
    height: 26 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.text,
  );
  static const price = TextStyle(
    fontFamily: _headings,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 23,
    height: 24 / 23,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.text,
  );
  static const cardTitle = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 16,
    height: 21 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.23,
    color: AppColors.text,
  );
  static const body = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontSize: 15,
    height: 22 / 15,
    color: AppColors.text,
  );
  static const label = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );
  static const caption = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontSize: 12,
    height: 17 / 12,
    color: AppColors.text,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.background,
    onSurface: AppColors.text,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      contentTextStyle: AppText.label.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
