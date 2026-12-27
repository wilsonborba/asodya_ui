import 'package:flutter/widgets.dart';

/// Canonical Asodya v3 spacing, responsive breakpoints, and fixed intrinsic
/// proportion guards (`AS3.RULE.01`).
abstract final class AsodyaSpacing {
  // Base 4px rhythm scale.
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  // Component padding presets.
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(md);
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(
    horizontal: 8.0,
    vertical: 3.0,
  );
  static const EdgeInsets buttonPaddingSmall = EdgeInsets.symmetric(
    horizontal: 12.0,
    vertical: 6.0,
  );
  static const EdgeInsets buttonPaddingMedium = EdgeInsets.symmetric(
    horizontal: 16.0,
    vertical: 10.0,
  );
  static const EdgeInsets buttonPaddingLarge = EdgeInsets.symmetric(
    horizontal: 20.0,
    vertical: 12.0,
  );

  // Responsive viewport breakpoints (AS3.RULE.01).
  static const double mobileMaxWidth = 599.0;
  static const double tabletMinWidth = 600.0;
  static const double desktopMinWidth = 1024.0;

  // Fixed intrinsic proportion guards (AS3.RULE.01).
  static const double formMaxWidth = 560.0;
  static const double cardDefaultMaxWidth = 560.0;
  static const double cardWideMaxWidth = 760.0;
  static const double dialogMaxWidth = 520.0;
  static const double contentMaxWidth = 1200.0;

  // Shell chrome metrics (AS3.CHROME.MATRIX.01).
  static const double topBarHeight = 56.0;
  static const double mobileHeaderHeight = 56.0;
  static const double publicDesktopTopBarHeight = 64.0;
  static const double workspaceDesktopTopBarHeight = 56.0;
  static const double mobileDrawerWidth = 288.0;
  static const double tabletDrawerWidth = 300.0;

  static bool isMobile(double width) => width < tabletMinWidth;

  static bool isTablet(double width) =>
      width >= tabletMinWidth && width < desktopMinWidth;

  static bool isDesktop(double width) => width >= desktopMinWidth;

  /// Canonical right drawer width: `300px` on tablet, `288px` on mobile,
  /// clamped safely to [viewportWidth].
  static double drawerWidthFor(double viewportWidth) {
    final double base =
        isTablet(viewportWidth) ? tabletDrawerWidth : mobileDrawerWidth;
    return base.clamp(0.0, viewportWidth).toDouble();
  }
}
