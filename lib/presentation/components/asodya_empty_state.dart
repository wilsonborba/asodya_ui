import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/asodya_cyber3d_catalog.dart';
import 'asodya_floating_avatar.dart';

/// Sizing mode controlling how [AsodyaEmptyState] selects its 3D artwork.
enum AsodyaStateSize {
  /// Selects 1 sculptural 3D icon when available width `< 520` logical pixels,
  /// and 1 transparent floating 3D character when width `>= 520`.
  auto,

  /// Forces 1 sculptural Cyberpunk 3D icon for compact cards and panels.
  compact,

  /// Forces 1 transparent floating 3D character for medium-to-large screens.
  hero,
}

/// Optional [ThemeExtension] allowing host themes to configure 3D presentation
/// preferences globally across all [AsodyaEmptyState] widgets.
@immutable
class AsodyaCyber3dTheme extends ThemeExtension<AsodyaCyber3dTheme> {
  const AsodyaCyber3dTheme({
    this.minimal3dMode = false,
    this.preferPrismIconsInDark = false,
  });

  /// When true, [AsodyaEmptyState] falls back to a crisp minimal 2D vector icon.
  final bool minimal3dMode;

  /// When true in Dark Mode, selects frosted cyber-prism glass 3D icons instead
  /// of dark anodized titanium satin icons.
  final bool preferPrismIconsInDark;

  @override
  AsodyaCyber3dTheme copyWith({
    bool? minimal3dMode,
    bool? preferPrismIconsInDark,
  }) {
    return AsodyaCyber3dTheme(
      minimal3dMode: minimal3dMode ?? this.minimal3dMode,
      preferPrismIconsInDark:
          preferPrismIconsInDark ?? this.preferPrismIconsInDark,
    );
  }

  @override
  AsodyaCyber3dTheme lerp(
    covariant ThemeExtension<AsodyaCyber3dTheme>? other,
    double t,
  ) {
    if (other is! AsodyaCyber3dTheme) {
      return this;
    }
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaCyber3dTheme &&
        other.minimal3dMode == minimal3dMode &&
        other.preferPrismIconsInDark == preferPrismIconsInDark;
  }

  @override
  int get hashCode => Object.hash(minimal3dMode, preferPrismIconsInDark);
}

/// Adaptive Asodya v3 empty and status state component.
///
/// Behavior obeys AS3.3D.FINAL and AS3.RULE.01:
/// - Compact containers (`maxWidth < 520` or [AsodyaStateSize.compact]): shows
///   1 sculptural multi-material Cyberpunk 3D icon paired to Light or Dark Mode.
/// - Medium-to-large containers (`maxWidth >= 520` or [AsodyaStateSize.hero]):
///   shows 1 transparent floating 3D character ([AsodyaFloatingAvatar]) with a
///   soft angled oval ground shadow and zero enclosing card border.
/// - Minimal mode (`minimal3dMode == true` via parameter or [AsodyaCyber3dTheme]):
///   falls back cleanly to a minimal 2D vector icon.
class AsodyaEmptyState extends StatelessWidget {
  const AsodyaEmptyState({
    super.key,
    required this.state,
    required this.title,
    this.body,
    this.size = AsodyaStateSize.auto,
    this.minimal3dMode,
    this.preferPrismInDark,
    this.castMember,
    this.pose,
    this.iconSize = 88.0,
    this.avatarHeight = 216.0,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.primaryAction,
    this.secondaryAction,
    this.fallbackIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
    this.maxContentWidth = 440.0,
    this.includePackage = true,
  });

  /// Key attached to the sculptural 3D icon widget in compact mode.
  static const Key compactIconKey = ValueKey<String>(
    'asodya_empty_state_compact_3d_icon',
  );

  /// Key attached to the floating 3D avatar widget in hero mode.
  static const Key heroAvatarKey = ValueKey<String>(
    'asodya_empty_state_hero_3d_avatar',
  );

  /// Key attached to the minimal 2D vector fallback icon when `minimal3dMode` is active.
  static const Key minimalVectorKey = ValueKey<String>(
    'asodya_empty_state_minimal_vector_icon',
  );

  /// Logical state driving default icon, cast member, pose, and fallback glyph.
  final AsodyaVisualState state;

  /// Crisp single-line or short headline explaining the current state.
  final String title;

  /// Optional concise helper copy beneath [title].
  final String? body;

  /// Adaptive or forced visual sizing mode.
  final AsodyaStateSize size;

  /// Explicit override for `minimal3dMode`. When null, reads [AsodyaCyber3dTheme].
  final bool? minimal3dMode;

  /// Explicit override to select prism glass icons in Dark Mode.
  final bool? preferPrismInDark;

  /// Optional cast member override for hero floating avatar mode.
  final AsodyaCastMember? castMember;

  /// Optional pose override for hero floating avatar mode.
  final AsodyaCastPose? pose;

  /// Side length of the sculptural 3D icon in compact mode.
  final double iconSize;

  /// Visual height of the transparent floating 3D character in hero mode.
  final double avatarHeight;

  /// Label for the default primary CTA button.
  final String? primaryActionLabel;

  /// Callback for the default primary CTA button.
  final VoidCallback? onPrimaryAction;

  /// Label for the default secondary action button.
  final String? secondaryActionLabel;

  /// Callback for the default secondary action button.
  final VoidCallback? onSecondaryAction;

  /// Optional custom primary action widget replacing the built-in primary button.
  final Widget? primaryAction;

  /// Optional custom secondary action widget replacing the built-in secondary button.
  final Widget? secondaryAction;

  /// Optional custom 2D vector icon widget rendered when `minimal3dMode` is true.
  ///
  /// Allows consuming apps to supply an `AsodyaIcon` directly while keeping a
  /// crisp zero-asset built-in vector fallback by default.
  final Widget? fallbackIcon;

  /// Outer padding around the centered empty state block.
  final EdgeInsetsGeometry padding;

  /// Intrinsic width bound for title and body copy per AS3.RULE.01.
  final double maxContentWidth;

  /// Passes `package: AsodyaCyber3dCatalog.packageName` when loading 3D assets.
  final bool includePackage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;
    final cyberTheme = theme.extension<AsodyaCyber3dTheme>();
    final effectiveMinimal = minimal3dMode ?? cyberTheme?.minimal3dMode ?? false;
    final effectivePrism =
        preferPrismInDark ?? cyberTheme?.preferPrismIconsInDark ?? false;

    final primaryInk =
        isDark ? const Color(0xFFF7F8FA) : const Color(0xFF0F172A);
    final mutedInk =
        isDark ? const Color(0xFF9BA3B8) : const Color(0xFF475569);
    final borderColor =
        isDark ? const Color(0xFF2B3040) : const Color(0xFFD4DAE8);
    final accentColor =
        isDark ? const Color(0xFF8C52FF) : const Color(0xFF7C3AED);
    final minimalContainerColor =
        isDark ? const Color(0xFF14161D) : const Color(0xFFEEF1F6);

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final useHeroAvatar = switch (size) {
          AsodyaStateSize.compact => false,
          AsodyaStateSize.hero => true,
          AsodyaStateSize.auto =>
            effectiveWidth >= AsodyaCyber3dCatalog.heroBreakpoint,
        };

        final Widget visual = _buildVisual(
          brightness: brightness,
          useHeroAvatar: useHeroAvatar,
          effectiveMinimal: effectiveMinimal,
          effectivePrism: effectivePrism,
          minimalStrokeColor: primaryInk,
          minimalAccentColor: accentColor,
          minimalContainerColor: minimalContainerColor,
          minimalBorderColor: borderColor,
        );

        final actions = _buildActions(
          accentColor: accentColor,
          primaryInk: primaryInk,
          borderColor: borderColor,
        );

        return Center(
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                visual,
                SizedBox(height: useHeroAvatar && !effectiveMinimal ? 18.0 : 16.0),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: (theme.textTheme.titleMedium ??
                                const TextStyle(fontSize: 18.0))
                            .copyWith(
                          color: primaryInk,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      if (body != null && body!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8.0),
                        Text(
                          body!,
                          textAlign: TextAlign.center,
                          style: (theme.textTheme.bodyMedium ??
                                  const TextStyle(fontSize: 14.0))
                              .copyWith(
                            color: mutedInk,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 20.0),
                  Wrap(
                    spacing: 12.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.center,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisual({
    required Brightness brightness,
    required bool useHeroAvatar,
    required bool effectiveMinimal,
    required bool effectivePrism,
    required Color minimalStrokeColor,
    required Color minimalAccentColor,
    required Color minimalContainerColor,
    required Color minimalBorderColor,
  }) {
    if (effectiveMinimal) {
      if (fallbackIcon != null) {
        return KeyedSubtree(
          key: minimalVectorKey,
          child: fallbackIcon!,
        );
      }
      return Semantics(
        image: true,
        label: AsodyaCyber3dCatalog.entryFor(state).semanticLabel,
        child: Container(
          key: minimalVectorKey,
          width: 56.0,
          height: 56.0,
          decoration: BoxDecoration(
            color: minimalContainerColor,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: minimalBorderColor),
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(26.0, 26.0),
            painter: _MinimalStateVectorPainter(
              state: state,
              strokeColor: minimalStrokeColor,
              accentColor: minimalAccentColor,
            ),
          ),
        ),
      );
    }

    if (useHeroAvatar) {
      return AsodyaFloatingAvatar.forState(
        key: heroAvatarKey,
        state: state,
        castMember: castMember,
        pose: pose,
        height: avatarHeight,
        includePackage: includePackage,
      );
    }

    final iconRef = AsodyaCyber3dCatalog.resolveIcon(
      state,
      brightness: brightness,
      preferPrismInDark: effectivePrism,
    );
    return Semantics(
      image: true,
      label: iconRef.semanticLabel,
      child: SizedBox(
        width: iconSize,
        height: iconSize,
        child: Image.asset(
          iconRef.assetPath,
          key: compactIconKey,
          package: includePackage ? iconRef.packageName : null,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }

  List<Widget> _buildActions({
    required Color accentColor,
    required Color primaryInk,
    required Color borderColor,
  }) {
    final result = <Widget>[];
    if (primaryAction != null) {
      result.add(primaryAction!);
    } else if (primaryActionLabel != null &&
        primaryActionLabel!.trim().isNotEmpty) {
      result.add(
        FilledButton(
          onPressed: onPrimaryAction,
          style: FilledButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: const Color(0xFFFFFFFF),
            padding: const EdgeInsets.symmetric(
              horizontal: 18.0,
              vertical: 12.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
          ),
          child: Text(primaryActionLabel!),
        ),
      );
    }

    if (secondaryAction != null) {
      result.add(secondaryAction!);
    } else if (secondaryActionLabel != null &&
        secondaryActionLabel!.trim().isNotEmpty) {
      result.add(
        OutlinedButton(
          onPressed: onSecondaryAction,
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryInk,
            side: BorderSide(color: borderColor),
            padding: const EdgeInsets.symmetric(
              horizontal: 18.0,
              vertical: 12.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
          ),
          child: Text(secondaryActionLabel!),
        ),
      );
    }
    return result;
  }
}

/// Clean minimal 2D vector glyph rendered when `minimal3dMode` is active.
class _MinimalStateVectorPainter extends CustomPainter {
  const _MinimalStateVectorPainter({
    required this.state,
    required this.strokeColor,
    required this.accentColor,
  });

  final AsodyaVisualState state;
  final Color strokeColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (state) {
      case AsodyaVisualState.emptyTasks:
      case AsodyaVisualState.emptyTickets:
      case AsodyaVisualState.documents:
        // Document card with two lines.
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.2, h * 0.12, w * 0.6, h * 0.76),
          const Radius.circular(3.0),
        );
        canvas.drawRRect(rect, stroke);
        canvas.drawLine(
          Offset(w * 0.34, h * 0.4),
          Offset(w * 0.66, h * 0.4),
          accent,
        );
        canvas.drawLine(
          Offset(w * 0.34, h * 0.58),
          Offset(w * 0.58, h * 0.58),
          stroke,
        );
      case AsodyaVisualState.emptySearch:
        // Magnifying glass.
        canvas.drawCircle(Offset(w * 0.44, h * 0.44), w * 0.26, stroke);
        canvas.drawLine(
          Offset(w * 0.63, h * 0.63),
          Offset(w * 0.84, h * 0.84),
          accent,
        );
      case AsodyaVisualState.emptyProjects:
      case AsodyaVisualState.notifications:
        // Folder frame.
        final path = Path()
          ..moveTo(w * 0.14, h * 0.28)
          ..lineTo(w * 0.42, h * 0.28)
          ..lineTo(w * 0.5, h * 0.38)
          ..lineTo(w * 0.86, h * 0.38)
          ..lineTo(w * 0.86, h * 0.78)
          ..lineTo(w * 0.14, h * 0.78)
          ..close();
        canvas.drawPath(path, stroke);
        canvas.drawLine(
          Offset(w * 0.26, h * 0.58),
          Offset(w * 0.56, h * 0.58),
          accent,
        );
      case AsodyaVisualState.error:
        // Alert diamond with exclamation mark.
        final path = Path()
          ..moveTo(w * 0.5, h * 0.14)
          ..lineTo(w * 0.86, h * 0.78)
          ..lineTo(w * 0.14, h * 0.78)
          ..close();
        canvas.drawPath(path, stroke);
        canvas.drawLine(
          Offset(w * 0.5, h * 0.38),
          Offset(w * 0.5, h * 0.56),
          accent,
        );
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.67),
          1.1,
          accent..style = PaintingStyle.fill,
        );
      case AsodyaVisualState.offline:
        // Cloud/signal slash.
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.64),
            width: w * 0.68,
            height: h * 0.68,
          ),
          math.pi * 1.15,
          math.pi * 0.7,
          false,
          stroke,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.68),
            width: w * 0.38,
            height: h * 0.38,
          ),
          math.pi * 1.15,
          math.pi * 0.7,
          false,
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.2, h * 0.22),
          Offset(w * 0.8, h * 0.82),
          accent,
        );
      case AsodyaVisualState.success:
      case AsodyaVisualState.welcome:
        // Shield/circle check.
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.36, stroke);
        final check = Path()
          ..moveTo(w * 0.33, h * 0.52)
          ..lineTo(w * 0.45, h * 0.64)
          ..lineTo(w * 0.69, h * 0.38);
        canvas.drawPath(check, accent);
      case AsodyaVisualState.thinking:
      case AsodyaVisualState.loading:
        // Concentric progress arc.
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.5),
          w * 0.34,
          stroke..color = strokeColor.withValues(alpha: 0.35),
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.5),
            width: w * 0.68,
            height: h * 0.68,
          ),
          -math.pi / 2,
          math.pi * 1.1,
          false,
          accent,
        );
      case AsodyaVisualState.security:
      case AsodyaVisualState.settings:
        // Lock body + shackle.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.22, h * 0.44, w * 0.56, h * 0.42),
            const Radius.circular(3.0),
          ),
          stroke,
        );
        canvas.drawArc(
          Rect.fromLTWH(w * 0.32, h * 0.16, w * 0.36, h * 0.42),
          math.pi,
          math.pi,
          false,
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.5, h * 0.58),
          Offset(w * 0.5, h * 0.72),
          accent,
        );
      case AsodyaVisualState.analytics:
        // Three rising bars.
        canvas.drawLine(
          Offset(w * 0.16, h * 0.8),
          Offset(w * 0.84, h * 0.8),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.28, h * 0.8),
          Offset(w * 0.28, h * 0.54),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.5, h * 0.8),
          Offset(w * 0.5, h * 0.38),
          accent,
        );
        canvas.drawLine(
          Offset(w * 0.72, h * 0.8),
          Offset(w * 0.72, h * 0.24),
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(_MinimalStateVectorPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.accentColor != accentColor;
  }
}
