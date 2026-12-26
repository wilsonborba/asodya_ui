import 'package:flutter/material.dart';

import 'asodya_colors.dart';
import 'asodya_motion_theme.dart';
import 'asodya_radius.dart';
import 'asodya_spacing.dart';
import 'asodya_theme_extension.dart';
import 'asodya_typography.dart';

/// Factory for canonical Asodya v3 Dark and Light [ThemeData].
abstract final class AsodyaTheme {
  /// Builds the canonical Asodya v3 Dark theme.
  static ThemeData dark({
    bool minimal3dMode = false,
    bool reducedMotion = false,
  }) {
    return _buildTheme(
      tokens: AsodyaColors.darkTokens,
      minimal3dMode: minimal3dMode,
      reducedMotion: reducedMotion,
    );
  }

  /// Builds the canonical Asodya v3 Light theme.
  static ThemeData light({
    bool minimal3dMode = false,
    bool reducedMotion = false,
  }) {
    return _buildTheme(
      tokens: AsodyaColors.lightTokens,
      minimal3dMode: minimal3dMode,
      reducedMotion: reducedMotion,
    );
  }

  /// Resolves whether [minimal3dMode] is enabled in [context].
  static bool isMinimal3dMode(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsodyaThemeExtension? ext = theme.extension<AsodyaThemeExtension>();
    if (ext != null) {
      return ext.minimal3dMode;
    }
    final AsodyaMotionTheme? motion = theme.extension<AsodyaMotionTheme>();
    return motion?.minimal3dMode ?? false;
  }

  static ThemeData _buildTheme({
    required AsodyaColorTokens tokens,
    required bool minimal3dMode,
    required bool reducedMotion,
  }) {
    final bool isDark = tokens.brightness == Brightness.dark;
    final AsodyaMotionTheme motion = AsodyaMotionTheme.standard(
      minimal3dMode: minimal3dMode,
      reducedMotion: reducedMotion,
    );
    final AsodyaThemeExtension extension = AsodyaThemeExtension(
      colors: tokens,
      minimal3dMode: minimal3dMode,
      motion: motion,
    );
    final TextTheme textTheme = AsodyaTypography.textTheme(
      primaryInk: tokens.inkPrimary,
      mutedInk: tokens.inkMuted,
    );

    final ColorScheme colorScheme = ColorScheme(
      brightness: tokens.brightness,
      primary: tokens.brandPurple,
      onPrimary: tokens.onBrandPurple,
      secondary: tokens.brandCyan,
      onSecondary: tokens.onBrandCyan,
      tertiary: tokens.brandGreen,
      onTertiary: tokens.onBrandGreen,
      error: tokens.semantic.danger.accent,
      onError: AsodyaColors.ceramicWhite,
      surface: tokens.surfaceL1,
      onSurface: tokens.inkPrimary,
      onSurfaceVariant: tokens.inkMuted,
      surfaceContainerLowest: tokens.canvas,
      surfaceContainerLow: tokens.surfaceL1,
      surfaceContainer: tokens.surfaceL1,
      surfaceContainerHigh: tokens.surfaceL2,
      surfaceContainerHighest: tokens.surfaceL2Hover,
      outline: tokens.border,
      outlineVariant: tokens.border.withValues(alpha: 0.6),
      shadow: AsodyaColors.obsidianBlack.withValues(alpha: isDark ? 0.5 : 0.08),
      scrim: AsodyaColors.obsidianBlack.withValues(alpha: 0.55),
      inverseSurface:
          isDark ? AsodyaColors.lightSurfaceL1 : AsodyaColors.darkSurfaceL1,
      onInverseSurface:
          isDark ? AsodyaColors.lightInkPrimary : AsodyaColors.darkInkPrimary,
      inversePrimary:
          isDark ? AsodyaColors.brandPurpleLight : AsodyaColors.brandPurpleDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: AsodyaTypography.uiFontFamily,
      fontFamilyFallback: AsodyaTypography.uiFontFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      cardColor: tokens.surfaceL1,
      dividerColor: tokens.border,
      focusColor: tokens.focusRing.withValues(alpha: 0.16),
      hoverColor: tokens.surfaceL2.withValues(alpha: 0.7),
      splashColor: tokens.brandPurple.withValues(alpha: 0.12),
      highlightColor: tokens.brandPurple.withValues(alpha: 0.06),
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: tokens.surfaceL1,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AsodyaRadius.cardBorder,
          side: BorderSide(color: tokens.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surfaceL1,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: AsodyaRadius.modalBorder,
          side: BorderSide(color: tokens.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceL1,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AsodyaSpacing.md,
          vertical: 11,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.inkMuted),
        border: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: tokens.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: tokens.semantic.danger.accent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(
            color: tokens.semantic.danger.accent,
            width: 2,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? AsodyaColors.lightSurfaceL1
              : AsodyaColors.obsidianSurface,
          borderRadius: AsodyaRadius.tagBorder,
          border: Border.all(
            color: isDark ? AsodyaColors.lightBorder : AsodyaColors.darkBorder,
          ),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: isDark
              ? AsodyaColors.lightInkPrimary
              : AsodyaColors.darkInkPrimary,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        extension,
        motion,
      ],
    );
  }
}
