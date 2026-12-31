import 'package:material_ui/material_ui.dart';

/// Colour tokens from the Figma file.
abstract final class AppColors {
  static const background = Color(0xFFF8F7F4);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF1B573E);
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

/// Horizontal page margin used on every screen.
const double kPageMargin = 28;

abstract final class AppText {
  static const _family = 'Inter';

  static const display = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
    color: AppColors.text,
  );
  static const section = TextStyle(
    fontFamily: _family,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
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
