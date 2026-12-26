import 'package:flutter/material.dart';

/// Semantic status tones for the 10 percent UI feedback color budget.
enum AsodyaSemanticTone {
  info,
  success,
  caution,
  warning,
  danger,
  neutral,
}

/// Paired rest and hover colors for one semantic UI tone.
///
/// Rest states use calm pastel fills while hover states shift to saturated
/// fills with high-contrast ink across both Dark and Light themes.
@immutable
class AsodyaSemanticColorSet {
  const AsodyaSemanticColorSet({
    required this.restFill,
    required this.restInk,
    required this.hoverFill,
    required this.hoverInk,
    required this.border,
    required this.accent,
  });

  final Color restFill;
  final Color restInk;
  final Color hoverFill;
  final Color hoverInk;
  final Color border;
  final Color accent;

  AsodyaSemanticColorSet copyWith({
    Color? restFill,
    Color? restInk,
    Color? hoverFill,
    Color? hoverInk,
    Color? border,
    Color? accent,
  }) {
    return AsodyaSemanticColorSet(
      restFill: restFill ?? this.restFill,
      restInk: restInk ?? this.restInk,
      hoverFill: hoverFill ?? this.hoverFill,
      hoverInk: hoverInk ?? this.hoverInk,
      border: border ?? this.border,
      accent: accent ?? this.accent,
    );
  }

  static AsodyaSemanticColorSet lerp(
    AsodyaSemanticColorSet a,
    AsodyaSemanticColorSet b,
    double t,
  ) {
    return AsodyaSemanticColorSet(
      restFill: Color.lerp(a.restFill, b.restFill, t)!,
      restInk: Color.lerp(a.restInk, b.restInk, t)!,
      hoverFill: Color.lerp(a.hoverFill, b.hoverFill, t)!,
      hoverInk: Color.lerp(a.hoverInk, b.hoverInk, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaSemanticColorSet &&
        other.restFill == restFill &&
        other.restInk == restInk &&
        other.hoverFill == hoverFill &&
        other.hoverInk == hoverInk &&
        other.border == border &&
        other.accent == accent;
  }

  @override
  int get hashCode => Object.hash(
        restFill,
        restInk,
        hoverFill,
        hoverInk,
        border,
        accent,
      );
}

/// Complete set of six semantic UI status color pairs for one theme brightness.
@immutable
class AsodyaSemanticPalette {
  const AsodyaSemanticPalette({
    required this.info,
    required this.success,
    required this.caution,
    required this.warning,
    required this.danger,
    required this.neutral,
  });

  final AsodyaSemanticColorSet info;
  final AsodyaSemanticColorSet success;
  final AsodyaSemanticColorSet caution;
  final AsodyaSemanticColorSet warning;
  final AsodyaSemanticColorSet danger;
  final AsodyaSemanticColorSet neutral;

  /// Returns the color set for [tone].
  AsodyaSemanticColorSet forTone(AsodyaSemanticTone tone) {
    switch (tone) {
      case AsodyaSemanticTone.info:
        return info;
      case AsodyaSemanticTone.success:
        return success;
      case AsodyaSemanticTone.caution:
        return caution;
      case AsodyaSemanticTone.warning:
        return warning;
      case AsodyaSemanticTone.danger:
        return danger;
      case AsodyaSemanticTone.neutral:
        return neutral;
    }
  }

  static AsodyaSemanticPalette lerp(
    AsodyaSemanticPalette a,
    AsodyaSemanticPalette b,
    double t,
  ) {
    return AsodyaSemanticPalette(
      info: AsodyaSemanticColorSet.lerp(a.info, b.info, t),
      success: AsodyaSemanticColorSet.lerp(a.success, b.success, t),
      caution: AsodyaSemanticColorSet.lerp(a.caution, b.caution, t),
      warning: AsodyaSemanticColorSet.lerp(a.warning, b.warning, t),
      danger: AsodyaSemanticColorSet.lerp(a.danger, b.danger, t),
      neutral: AsodyaSemanticColorSet.lerp(a.neutral, b.neutral, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaSemanticPalette &&
        other.info == info &&
        other.success == success &&
        other.caution == caution &&
        other.warning == warning &&
        other.danger == danger &&
        other.neutral == neutral;
  }

  @override
  int get hashCode => Object.hash(
        info,
        success,
        caution,
        warning,
        danger,
        neutral,
      );
}

/// Theme-paired 85/10/5 color tokens for Asodya Dark or Light mode.
///
/// Brand accents are restricted strictly to Purple, Green, Cyan, Obsidian
/// Black, and Ceramic White. Orange exists only inside [semantic.warning].
@immutable
class AsodyaColorTokens {
  const AsodyaColorTokens({
    required this.brightness,
    required this.canvas,
    required this.surfaceL1,
    required this.surfaceL2,
    required this.surfaceL2Hover,
    required this.border,
    required this.inkPrimary,
    required this.inkMuted,
    required this.brandPurple,
    required this.brandPurpleHover,
    required this.onBrandPurple,
    required this.brandGreen,
    required this.brandGreenHover,
    required this.onBrandGreen,
    required this.brandCyan,
    required this.brandCyanHover,
    required this.onBrandCyan,
    required this.obsidianBlack,
    required this.obsidianSurface,
    required this.ceramicWhite,
    required this.focusRing,
    required this.semantic,
  });

  final Brightness brightness;

  // 85 percent neutral surface and ink hierarchy.
  final Color canvas;
  final Color surfaceL1;
  final Color surfaceL2;
  final Color surfaceL2Hover;
  final Color border;
  final Color inkPrimary;
  final Color inkMuted;

  // 5 percent brand accent palette (Purple, Green, Cyan, Obsidian, White).
  final Color brandPurple;
  final Color brandPurpleHover;
  final Color onBrandPurple;
  final Color brandGreen;
  final Color brandGreenHover;
  final Color onBrandGreen;
  final Color brandCyan;
  final Color brandCyanHover;
  final Color onBrandCyan;
  final Color obsidianBlack;
  final Color obsidianSurface;
  final Color ceramicWhite;
  final Color focusRing;

  // 10 percent semantic UI status colors.
  final AsodyaSemanticPalette semantic;

  /// All brand accent colors allowed for this brightness.
  List<Color> get brandAccents => <Color>[
        brandPurple,
        brandPurpleHover,
        brandGreen,
        brandGreenHover,
        brandCyan,
        brandCyanHover,
        obsidianBlack,
        obsidianSurface,
        ceramicWhite,
      ];

  AsodyaColorTokens copyWith({
    Brightness? brightness,
    Color? canvas,
    Color? surfaceL1,
    Color? surfaceL2,
    Color? surfaceL2Hover,
    Color? border,
    Color? inkPrimary,
    Color? inkMuted,
    Color? brandPurple,
    Color? brandPurpleHover,
    Color? onBrandPurple,
    Color? brandGreen,
    Color? brandGreenHover,
    Color? onBrandGreen,
    Color? brandCyan,
    Color? brandCyanHover,
    Color? onBrandCyan,
    Color? obsidianBlack,
    Color? obsidianSurface,
    Color? ceramicWhite,
    Color? focusRing,
    AsodyaSemanticPalette? semantic,
  }) {
    return AsodyaColorTokens(
      brightness: brightness ?? this.brightness,
      canvas: canvas ?? this.canvas,
      surfaceL1: surfaceL1 ?? this.surfaceL1,
      surfaceL2: surfaceL2 ?? this.surfaceL2,
      surfaceL2Hover: surfaceL2Hover ?? this.surfaceL2Hover,
      border: border ?? this.border,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkMuted: inkMuted ?? this.inkMuted,
      brandPurple: brandPurple ?? this.brandPurple,
      brandPurpleHover: brandPurpleHover ?? this.brandPurpleHover,
      onBrandPurple: onBrandPurple ?? this.onBrandPurple,
      brandGreen: brandGreen ?? this.brandGreen,
      brandGreenHover: brandGreenHover ?? this.brandGreenHover,
      onBrandGreen: onBrandGreen ?? this.onBrandGreen,
      brandCyan: brandCyan ?? this.brandCyan,
      brandCyanHover: brandCyanHover ?? this.brandCyanHover,
      onBrandCyan: onBrandCyan ?? this.onBrandCyan,
      obsidianBlack: obsidianBlack ?? this.obsidianBlack,
      obsidianSurface: obsidianSurface ?? this.obsidianSurface,
      ceramicWhite: ceramicWhite ?? this.ceramicWhite,
      focusRing: focusRing ?? this.focusRing,
      semantic: semantic ?? this.semantic,
    );
  }

  static AsodyaColorTokens lerp(
    AsodyaColorTokens a,
    AsodyaColorTokens b,
    double t,
  ) {
    return AsodyaColorTokens(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      canvas: Color.lerp(a.canvas, b.canvas, t)!,
      surfaceL1: Color.lerp(a.surfaceL1, b.surfaceL1, t)!,
      surfaceL2: Color.lerp(a.surfaceL2, b.surfaceL2, t)!,
      surfaceL2Hover: Color.lerp(a.surfaceL2Hover, b.surfaceL2Hover, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      inkPrimary: Color.lerp(a.inkPrimary, b.inkPrimary, t)!,
      inkMuted: Color.lerp(a.inkMuted, b.inkMuted, t)!,
      brandPurple: Color.lerp(a.brandPurple, b.brandPurple, t)!,
      brandPurpleHover: Color.lerp(a.brandPurpleHover, b.brandPurpleHover, t)!,
      onBrandPurple: Color.lerp(a.onBrandPurple, b.onBrandPurple, t)!,
      brandGreen: Color.lerp(a.brandGreen, b.brandGreen, t)!,
      brandGreenHover: Color.lerp(a.brandGreenHover, b.brandGreenHover, t)!,
      onBrandGreen: Color.lerp(a.onBrandGreen, b.onBrandGreen, t)!,
      brandCyan: Color.lerp(a.brandCyan, b.brandCyan, t)!,
      brandCyanHover: Color.lerp(a.brandCyanHover, b.brandCyanHover, t)!,
      onBrandCyan: Color.lerp(a.onBrandCyan, b.onBrandCyan, t)!,
      obsidianBlack: Color.lerp(a.obsidianBlack, b.obsidianBlack, t)!,
      obsidianSurface: Color.lerp(a.obsidianSurface, b.obsidianSurface, t)!,
      ceramicWhite: Color.lerp(a.ceramicWhite, b.ceramicWhite, t)!,
      focusRing: Color.lerp(a.focusRing, b.focusRing, t)!,
      semantic: AsodyaSemanticPalette.lerp(a.semantic, b.semantic, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaColorTokens &&
        other.brightness == brightness &&
        other.canvas == canvas &&
        other.surfaceL1 == surfaceL1 &&
        other.surfaceL2 == surfaceL2 &&
        other.surfaceL2Hover == surfaceL2Hover &&
        other.border == border &&
        other.inkPrimary == inkPrimary &&
        other.inkMuted == inkMuted &&
        other.brandPurple == brandPurple &&
        other.brandPurpleHover == brandPurpleHover &&
        other.onBrandPurple == onBrandPurple &&
        other.brandGreen == brandGreen &&
        other.brandGreenHover == brandGreenHover &&
        other.onBrandGreen == onBrandGreen &&
        other.brandCyan == brandCyan &&
        other.brandCyanHover == brandCyanHover &&
        other.onBrandCyan == onBrandCyan &&
        other.obsidianBlack == obsidianBlack &&
        other.obsidianSurface == obsidianSurface &&
        other.ceramicWhite == ceramicWhite &&
        other.focusRing == focusRing &&
        other.semantic == semantic;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        brightness,
        canvas,
        surfaceL1,
        surfaceL2,
        surfaceL2Hover,
        border,
        inkPrimary,
        inkMuted,
        brandPurple,
        brandPurpleHover,
        onBrandPurple,
        brandGreen,
        brandGreenHover,
        onBrandGreen,
        brandCyan,
        brandCyanHover,
        onBrandCyan,
        obsidianBlack,
        obsidianSurface,
        ceramicWhite,
        focusRing,
        semantic,
      ]);
}

/// Canonical Asodya v3 color constants following the 85/10/5 color budget.
abstract final class AsodyaColors {
  // 85 percent neutral surfaces: Dark mode.
  static const Color darkCanvas = Color(0xFF0B0C10);
  static const Color darkSurfaceL1 = Color(0xFF14161D);
  static const Color darkSurfaceL2 = Color(0xFF1C1F29);
  static const Color darkSurfaceL2Hover = Color(0xFF252936);
  static const Color darkBorder = Color(0xFF2B3040);
  static const Color darkInkPrimary = Color(0xFFF7F8FA);
  static const Color darkInkMuted = Color(0xFF9BA3B8);

  // 85 percent neutral surfaces: Light mode.
  static const Color lightCanvas = Color(0xFFF7F8FA);
  static const Color lightSurfaceL1 = Color(0xFFFFFFFF);
  static const Color lightSurfaceL2 = Color(0xFFEEF1F6);
  static const Color lightSurfaceL2Hover = Color(0xFFE2E7F0);
  static const Color lightBorder = Color(0xFFD4DAE8);
  static const Color lightInkPrimary = Color(0xFF0F172A);
  static const Color lightInkMuted = Color(0xFF475569);

  // 5 percent brand accents: Electric Purple.
  static const Color brandPurpleDark = Color(0xFF8C52FF);
  static const Color brandPurpleDarkHover = Color(0xFF9B66FF);
  static const Color brandPurpleLight = Color(0xFF7C3AED);
  static const Color brandPurpleLightHover = Color(0xFF6D28D9);

  // 5 percent brand accents: Fluorescent Green (dark) and Forest Emerald (light).
  // Never place light or neon green on white backgrounds.
  static const Color brandGreenDark = Color(0xFF65E800);
  static const Color brandGreenDarkHover = Color(0xFF6EFF00);
  static const Color brandGreenLight = Color(0xFF247A00);
  static const Color brandGreenLightHover = Color(0xFF1B5E00);

  // 5 percent brand accents: Cyber Cyan.
  static const Color brandCyanDark = Color(0xFF22D3EE);
  static const Color brandCyanDarkSecondary = Color(0xFF0EA5E9);
  static const Color brandCyanLight = Color(0xFF0284C7);
  static const Color brandCyanLightHover = Color(0xFF0369A1);

  // 5 percent brand neutrals: Obsidian Black and Ceramic White.
  static const Color obsidianBlack = Color(0xFF0D0F14);
  static const Color obsidianSurface = Color(0xFF1B1F2C);
  static const Color ceramicWhite = Color(0xFFFFFFFF);

  // Semantic danger action colors for destructive controls.
  static const Color dangerSolid = Color(0xFFDC2626);
  static const Color dangerSolidHover = Color(0xFFB91C1C);

  /// 10 percent semantic status palette for Dark mode (WCAG AAA contrast).
  ///
  /// Orange (#FF9100) is strictly confined to the semantic warning tone.
  static const AsodyaSemanticPalette darkSemantic = AsodyaSemanticPalette(
    info: AsodyaSemanticColorSet(
      restFill: Color(0xFF112638),
      restInk: Color(0xFFBAE6FD),
      hoverFill: Color(0xFF22D3EE),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF1E4E6D),
      accent: Color(0xFF22D3EE),
    ),
    success: AsodyaSemanticColorSet(
      restFill: Color(0xFF132A12),
      restInk: Color(0xFFC7F9A6),
      hoverFill: Color(0xFF65E800),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF295C1F),
      accent: Color(0xFF65E800),
    ),
    caution: AsodyaSemanticColorSet(
      restFill: Color(0xFF2C230C),
      restInk: Color(0xFFFEF08A),
      hoverFill: Color(0xFFFACC15),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF634F16),
      accent: Color(0xFFFACC15),
    ),
    warning: AsodyaSemanticColorSet(
      restFill: Color(0xFF301E0E),
      restInk: Color(0xFFFED7AA),
      hoverFill: Color(0xFFFF9100),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF7A4414),
      accent: Color(0xFFFF9100),
    ),
    danger: AsodyaSemanticColorSet(
      restFill: Color(0xFF331419),
      restInk: Color(0xFFFECDD3),
      hoverFill: Color(0xFFFB7185),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF7A2433),
      accent: Color(0xFFF43F5E),
    ),
    neutral: AsodyaSemanticColorSet(
      restFill: Color(0xFF1F2430),
      restInk: Color(0xFFE2E8F0),
      hoverFill: Color(0xFFCBD5E1),
      hoverInk: Color(0xFF0B0C10),
      border: Color(0xFF394154),
      accent: Color(0xFF9BA3B8),
    ),
  );

  /// 10 percent semantic status palette for Light mode (WCAG AAA contrast).
  ///
  /// Orange (#D95B00) is strictly confined to the semantic warning tone.
  static const AsodyaSemanticPalette lightSemantic = AsodyaSemanticPalette(
    info: AsodyaSemanticColorSet(
      restFill: Color(0xFFE0F2FE),
      restInk: Color(0xFF0C4A6E),
      hoverFill: Color(0xFF075985),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFF7DD3FC),
      accent: Color(0xFF0284C7),
    ),
    success: AsodyaSemanticColorSet(
      restFill: Color(0xFFE6F4EA),
      restInk: Color(0xFF14532D),
      hoverFill: Color(0xFF1E6600),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFF86EFAC),
      accent: Color(0xFF247A00),
    ),
    caution: AsodyaSemanticColorSet(
      restFill: Color(0xFFFEF9C3),
      restInk: Color(0xFF633D00),
      hoverFill: Color(0xFF713F12),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFFFDE047),
      accent: Color(0xFFA16207),
    ),
    warning: AsodyaSemanticColorSet(
      restFill: Color(0xFFFFEDD5),
      restInk: Color(0xFF7C2D12),
      hoverFill: Color(0xFF9A3412),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFFFDBA74),
      accent: Color(0xFFD95B00),
    ),
    danger: AsodyaSemanticColorSet(
      restFill: Color(0xFFFEE2E2),
      restInk: Color(0xFF7F1D1D),
      hoverFill: Color(0xFF991B1B),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFFFCA5A5),
      accent: Color(0xFFDC2626),
    ),
    neutral: AsodyaSemanticColorSet(
      restFill: Color(0xFFEEF1F6),
      restInk: Color(0xFF1E293B),
      hoverFill: Color(0xFF334155),
      hoverInk: Color(0xFFFFFFFF),
      border: Color(0xFFCBD5E1),
      accent: Color(0xFF64748B),
    ),
  );

  /// Complete resolved Dark mode token set.
  static const AsodyaColorTokens darkTokens = AsodyaColorTokens(
    brightness: Brightness.dark,
    canvas: darkCanvas,
    surfaceL1: darkSurfaceL1,
    surfaceL2: darkSurfaceL2,
    surfaceL2Hover: darkSurfaceL2Hover,
    border: darkBorder,
    inkPrimary: darkInkPrimary,
    inkMuted: darkInkMuted,
    brandPurple: brandPurpleDark,
    brandPurpleHover: brandPurpleDarkHover,
    onBrandPurple: ceramicWhite,
    brandGreen: brandGreenDark,
    brandGreenHover: brandGreenDarkHover,
    onBrandGreen: darkCanvas,
    brandCyan: brandCyanDark,
    brandCyanHover: brandCyanDarkSecondary,
    onBrandCyan: darkCanvas,
    obsidianBlack: obsidianBlack,
    obsidianSurface: obsidianSurface,
    ceramicWhite: ceramicWhite,
    focusRing: brandCyanDark,
    semantic: darkSemantic,
  );

  /// Complete resolved Light mode token set.
  static const AsodyaColorTokens lightTokens = AsodyaColorTokens(
    brightness: Brightness.light,
    canvas: lightCanvas,
    surfaceL1: lightSurfaceL1,
    surfaceL2: lightSurfaceL2,
    surfaceL2Hover: lightSurfaceL2Hover,
    border: lightBorder,
    inkPrimary: lightInkPrimary,
    inkMuted: lightInkMuted,
    brandPurple: brandPurpleLight,
    brandPurpleHover: brandPurpleLightHover,
    onBrandPurple: ceramicWhite,
    brandGreen: brandGreenLight,
    brandGreenHover: brandGreenLightHover,
    onBrandGreen: ceramicWhite,
    brandCyan: brandCyanLight,
    brandCyanHover: brandCyanLightHover,
    onBrandCyan: ceramicWhite,
    obsidianBlack: obsidianBlack,
    obsidianSurface: obsidianSurface,
    ceramicWhite: ceramicWhite,
    focusRing: brandPurpleLight,
    semantic: lightSemantic,
  );
}
