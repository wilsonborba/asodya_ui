import 'package:flutter/material.dart';

/// Motion timings and 3D presentation preference (`minimal3dMode`) exposed as
/// a Flutter [ThemeExtension].
@immutable
class AsodyaMotionTheme extends ThemeExtension<AsodyaMotionTheme> {
  const AsodyaMotionTheme({
    this.minimal3dMode = false,
    this.reducedMotion = false,
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 180),
    this.slow = const Duration(milliseconds: 280),
    this.standardCurve = Curves.easeOutCubic,
    this.emphasizedCurve = Curves.easeInOutCubic,
  });

  /// Default Asodya motion configuration with 3D visuals enabled.
  const AsodyaMotionTheme.standard({
    bool minimal3dMode = false,
    bool reducedMotion = false,
  }) : this(
          minimal3dMode: minimal3dMode,
          reducedMotion: reducedMotion,
        );

  /// Motion configuration with [minimal3dMode] enabled so 3D illustrations
  /// fall back cleanly to 2D icons.
  const AsodyaMotionTheme.minimal3d({
    bool reducedMotion = false,
  }) : this(
          minimal3dMode: true,
          reducedMotion: reducedMotion,
        );

  /// When true, components replace decorative 3D icons and avatars with crisp
  /// 2D workflow icons.
  final bool minimal3dMode;

  /// When true, component transitions resolve to [Duration.zero].
  final bool reducedMotion;

  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Curve standardCurve;
  final Curve emphasizedCurve;

  Duration get effectiveFast => reducedMotion ? Duration.zero : fast;
  Duration get effectiveNormal => reducedMotion ? Duration.zero : normal;
  Duration get effectiveSlow => reducedMotion ? Duration.zero : slow;

  /// Reads [AsodyaMotionTheme] from [context], falling back to the standard
  /// preset when no extension is registered.
  static AsodyaMotionTheme of(BuildContext context) {
    return Theme.of(context).extension<AsodyaMotionTheme>() ??
        const AsodyaMotionTheme.standard();
  }

  @override
  AsodyaMotionTheme copyWith({
    bool? minimal3dMode,
    bool? reducedMotion,
    Duration? fast,
    Duration? normal,
    Duration? slow,
    Curve? standardCurve,
    Curve? emphasizedCurve,
  }) {
    return AsodyaMotionTheme(
      minimal3dMode: minimal3dMode ?? this.minimal3dMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
      standardCurve: standardCurve ?? this.standardCurve,
      emphasizedCurve: emphasizedCurve ?? this.emphasizedCurve,
    );
  }

  @override
  AsodyaMotionTheme lerp(
    covariant ThemeExtension<AsodyaMotionTheme>? other,
    double t,
  ) {
    if (other is! AsodyaMotionTheme) {
      return this;
    }
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaMotionTheme &&
        other.minimal3dMode == minimal3dMode &&
        other.reducedMotion == reducedMotion &&
        other.fast == fast &&
        other.normal == normal &&
        other.slow == slow &&
        other.standardCurve == standardCurve &&
        other.emphasizedCurve == emphasizedCurve;
  }

  @override
  int get hashCode => Object.hash(
        minimal3dMode,
        reducedMotion,
        fast,
        normal,
        slow,
        standardCurve,
        emphasizedCurve,
      );
}
