import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/asodya_cyber3d_catalog.dart';

/// Renders a transparent floating 3D Asodya cast character or robot with a
/// subtle angled oval ground shadow underneath.
///
/// Obeys AS3.3D.FINAL (C3D4_fluent):
/// - Never encloses the avatar in a bordered card or opaque rectangle frame.
/// - Preserves 100% alpha transparency so the host surface shows seamlessly.
/// - Grounds the floating figure with a soft slanted oval shadow on both Light
///   Mode and Dark Mode surfaces.
class AsodyaFloatingAvatar extends StatelessWidget {
  /// Creates a floating 3D avatar for a specific [castMember] and [pose].
  const AsodyaFloatingAvatar({
    super.key,
    required this.castMember,
    this.pose = AsodyaCastPose.welcome,
    this.height = 220.0,
    this.maxWidth = 280.0,
    this.showGroundShadow = true,
    this.shadowAngleDegrees = -7.0,
    this.shadowOpacity,
    this.semanticLabel,
    this.includePackage = true,
    this.filterQuality = FilterQuality.medium,
  })  : _state = null,
        _assetOverride = null;

  /// Creates a floating 3D avatar resolved from a logical [state].
  const AsodyaFloatingAvatar.forState({
    super.key,
    required AsodyaVisualState state,
    this.castMember,
    this.pose,
    this.height = 220.0,
    this.maxWidth = 280.0,
    this.showGroundShadow = true,
    this.shadowAngleDegrees = -7.0,
    this.shadowOpacity,
    this.semanticLabel,
    this.includePackage = true,
    this.filterQuality = FilterQuality.medium,
  })  : _state = state,
        _assetOverride = null;

  /// Creates a floating 3D avatar directly from an [AsodyaCyber3dAssetRef].
  const AsodyaFloatingAvatar.fromAsset({
    super.key,
    required AsodyaCyber3dAssetRef asset,
    this.height = 220.0,
    this.maxWidth = 280.0,
    this.showGroundShadow = true,
    this.shadowAngleDegrees = -7.0,
    this.shadowOpacity,
    this.semanticLabel,
    this.includePackage = true,
    this.filterQuality = FilterQuality.medium,
  })  : _assetOverride = asset,
        _state = null,
        castMember = null,
        pose = null;

  /// Key attached to the angled oval ground shadow painter for widget testing.
  static const Key groundShadowKey = ValueKey<String>(
    'asodya_floating_avatar_ground_shadow',
  );

  /// Key attached to the floating avatar image widget for widget testing.
  static const Key avatarImageKey = ValueKey<String>(
    'asodya_floating_avatar_image',
  );

  final AsodyaVisualState? _state;
  final AsodyaCyber3dAssetRef? _assetOverride;

  /// Cast member to display.
  final AsodyaCastMember? castMember;

  /// Action or status pose to display.
  final AsodyaCastPose? pose;

  /// Target visual height for the floating character in logical pixels.
  final double height;

  /// Maximum width bound so wide assets (such as the drone) keep calm proportions.
  final double maxWidth;

  /// Draws the subtle angled oval ground shadow beneath the character feet.
  final bool showGroundShadow;

  /// Slant angle of the oval ground shadow in degrees.
  final double shadowAngleDegrees;

  /// Optional shadow opacity override in `[0.0, 1.0]`.
  final double? shadowOpacity;

  /// Optional screen-reader label override.
  final String? semanticLabel;

  /// Passes `package: AsodyaCyber3dCatalog.packageName` to [Image.asset].
  final bool includePackage;

  /// Image sampling quality.
  final FilterQuality filterQuality;

  /// Resolves the active [AsodyaCyber3dAssetRef] for this widget configuration.
  AsodyaCyber3dAssetRef resolveAsset() {
    if (_assetOverride != null) {
      return _assetOverride;
    }
    if (_state != null) {
      return AsodyaCyber3dCatalog.resolveStateAvatar(
        _state,
        castMember: castMember,
        pose: pose,
      );
    }
    return AsodyaCyber3dCatalog.resolveAvatar(
      member: castMember ?? AsodyaCastMember.blackGuy,
      pose: pose ?? AsodyaCastPose.welcome,
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = resolveAsset();
    final brightness = Theme.of(context).brightness;
    final effectiveLabel = semanticLabel ?? asset.semanticLabel;
    final naturalWidth = (height * asset.aspectRatio).clamp(84.0, maxWidth);
    final shadowWidth = (naturalWidth * 0.88).clamp(96.0, maxWidth * 0.92);
    final shadowHeight = (height * 0.14).clamp(18.0, 34.0);
    final shadowOverlap = shadowHeight * 0.42;

    final effectiveShadowOpacity = shadowOpacity ??
        (brightness == Brightness.dark ? 0.56 : 0.24);
    final shadowBaseColor = brightness == Brightness.dark
        ? const Color(0xFF000000)
        : const Color(0xFF0F172A);

    return Semantics(
      image: true,
      label: effectiveLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: math.max(naturalWidth, shadowWidth),
          height: showGroundShadow
              ? height + shadowHeight - shadowOverlap
              : height,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              if (showGroundShadow)
                Positioned(
                  bottom: 0,
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: groundShadowKey,
                      size: Size(shadowWidth, shadowHeight),
                      painter: _AngledGroundShadowPainter(
                        color: shadowBaseColor,
                        opacity: effectiveShadowOpacity,
                        angleRadians: shadowAngleDegrees * math.pi / 180.0,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 0,
                child: SizedBox(
                  width: naturalWidth,
                  height: height,
                  child: Image.asset(
                    asset.assetPath,
                    key: avatarImageKey,
                    package: includePackage ? asset.packageName : null,
                    fit: BoxFit.contain,
                    filterQuality: filterQuality,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AngledGroundShadowPainter extends CustomPainter {
  const _AngledGroundShadowPainter({
    required this.color,
    required this.opacity,
    required this.angleRadians,
  });

  final Color color;
  final double opacity;
  final double angleRadians;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rx = size.width * 0.48;
    final ry = size.height * 0.42;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRadians);
    // Perspective skew along X gives a natural angled floor projection.
    canvas.skew(-0.22, 0.0);

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );

    final ambientPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: opacity * 0.45),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(outerRect);

    canvas.drawOval(outerRect, ambientPaint);

    // Tighter contact core directly under the feet or base.
    final coreRect = Rect.fromCenter(
      center: Offset(0, -ry * 0.06),
      width: rx * 1.1,
      height: ry * 0.9,
    );
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: (opacity * 0.72).clamp(0.0, 1.0)),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(coreRect);

    canvas.drawOval(coreRect, corePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AngledGroundShadowPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.opacity != opacity ||
        oldDelegate.angleRadians != angleRadians;
  }
}
