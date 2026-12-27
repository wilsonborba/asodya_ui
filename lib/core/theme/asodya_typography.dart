import 'package:flutter/material.dart';

/// Canonical Asodya v3 typography tokens.
///
/// Primary UI uses bundled `Ubuntu Sans` with `IBM Plex Sans Thai` fallback for
/// Thai script, and `Ubuntu Sans Mono` for code, identifiers, keys, and
/// timestamps. Package-qualified family names ensure every app depending on
/// `asodya_ui` resolves the bundled font assets automatically.
abstract final class AsodyaTypography {
  static const String fontPackage = 'asodya_ui';
  static const String uiFontFamily = 'packages/asodya_ui/Ubuntu Sans';
  static const String thaiFontFamily = 'packages/asodya_ui/IBM Plex Sans Thai';
  static const String monoFontFamily = 'packages/asodya_ui/Ubuntu Sans Mono';

  static const List<String> uiFontFallback = <String>[
    thaiFontFamily,
    'Ubuntu Sans',
    'IBM Plex Sans Thai',
    'sans-serif',
  ];

  static const List<String> monoFontFallback = <String>[
    thaiFontFamily,
    'Ubuntu Sans Mono',
    'monospace',
  ];

  /// Builds the canonical Material 3 [TextTheme] paired to [primaryInk] and
  /// [mutedInk].
  static TextTheme textTheme({
    required Color primaryInk,
    required Color mutedInk,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 40,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: primaryInk,
      ),
      displayMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: primaryInk,
      ),
      displaySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: primaryInk,
      ),
      headlineLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 24,
        height: 1.28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        color: primaryInk,
      ),
      headlineMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      headlineSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 15,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryInk,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryInk,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: mutedInk,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: primaryInk,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: mutedInk,
      ),
    );
  }

  /// Monospace style (`Ubuntu Sans Mono`) with tabular figures for IDs, keys,
  /// code snippets, and version labels.
  static TextStyle monoStyle({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double height = 1.35,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontFamilyFallback: monoFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  /// Thai-primary text style (`IBM Plex Sans Thai`) with `Ubuntu Sans` fallback.
  static TextStyle thaiStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double height = 1.55,
  }) {
    return TextStyle(
      fontFamily: thaiFontFamily,
      fontFamilyFallback: const <String>[uiFontFamily, 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }
}
