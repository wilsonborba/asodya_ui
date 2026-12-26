import 'package:flutter/material.dart';

import 'asodya_colors.dart';
import 'asodya_motion_theme.dart';

/// Primary Asodya v3 [ThemeExtension] carrying resolved 85/10/5 color tokens,
/// [minimal3dMode], and motion settings.
@immutable
class AsodyaThemeExtension extends ThemeExtension<AsodyaThemeExtension> {
  const AsodyaThemeExtension({
    required this.colors,
    this.minimal3dMode = false,
    this.motion = const AsodyaMotionTheme.standard(),
  });

  const AsodyaThemeExtension.dark({
    bool minimal3dMode = false,
    AsodyaMotionTheme motion = const AsodyaMotionTheme.standard(),
  }) : this(
          colors: AsodyaColors.darkTokens,
          minimal3dMode: minimal3dMode,
          motion: motion,
        );

  const AsodyaThemeExtension.light({
    bool minimal3dMode = false,
    AsodyaMotionTheme motion = const AsodyaMotionTheme.standard(),
  }) : this(
          colors: AsodyaColors.lightTokens,
          minimal3dMode: minimal3dMode,
          motion: motion,
        );

  final AsodyaColorTokens colors;
  final bool minimal3dMode;
  final AsodyaMotionTheme motion;

  Brightness get brightness => colors.brightness;
  bool get isDark => colors.brightness == Brightness.dark;

  /// Reads [AsodyaThemeExtension] from [context], falling back cleanly to the
  /// matching brightness preset if not registered.
  static AsodyaThemeExtension of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsodyaThemeExtension? ext = theme.extension<AsodyaThemeExtension>();
    if (ext != null) {
      return ext;
    }
    final AsodyaMotionTheme? motion = theme.extension<AsodyaMotionTheme>();
    final bool minimal3d = motion?.minimal3dMode ?? false;
    final bool reduced = motion?.reducedMotion ?? false;
    final AsodyaMotionTheme resolvedMotion = AsodyaMotionTheme.standard(
      minimal3dMode: minimal3d,
      reducedMotion: reduced,
    );
    return theme.brightness == Brightness.dark
        ? AsodyaThemeExtension.dark(
            minimal3dMode: minimal3d,
            motion: resolvedMotion,
          )
        : AsodyaThemeExtension.light(
            minimal3dMode: minimal3d,
            motion: resolvedMotion,
          );
  }

  @override
  AsodyaThemeExtension copyWith({
    AsodyaColorTokens? colors,
    bool? minimal3dMode,
    AsodyaMotionTheme? motion,
  }) {
    final bool nextMinimal3d = minimal3dMode ?? this.minimal3dMode;
    final AsodyaMotionTheme nextMotion =
        (motion ?? this.motion).copyWith(minimal3dMode: nextMinimal3d);
    return AsodyaThemeExtension(
      colors: colors ?? this.colors,
      minimal3dMode: nextMinimal3d,
      motion: nextMotion,
    );
  }

  @override
  AsodyaThemeExtension lerp(
    covariant ThemeExtension<AsodyaThemeExtension>? other,
    double t,
  ) {
    if (other is! AsodyaThemeExtension) {
      return this;
    }
    return AsodyaThemeExtension(
      colors: AsodyaColorTokens.lerp(colors, other.colors, t),
      minimal3dMode: t < 0.5 ? minimal3dMode : other.minimal3dMode,
      motion: motion.lerp(other.motion, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaThemeExtension &&
        other.colors == colors &&
        other.minimal3dMode == minimal3dMode &&
        other.motion == motion;
  }

  @override
  int get hashCode => Object.hash(colors, minimal3dMode, motion);
}
