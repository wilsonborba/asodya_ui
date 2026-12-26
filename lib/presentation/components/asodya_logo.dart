import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/models/asodya_app_id.dart';

/// Rendering format preference for [AsodyaLogo].
enum AsodyaLogoFormat {
  /// Uses the exact original `asodya_logo.png` for `asodya`, `supports`,
  /// `profile`, and `admin`; locked PNG exports for sub-apps with embedded
  /// `<text>` glyphs (`tasks`, `annotations`, `parallax`) so typography stays
  /// identical across platforms; and locked SVG assets for pure-vector
  /// sub-apps (`certifications`, `cortex`, `reports`, `oryzelo`).
  auto,

  /// Renders the locked SVG asset for the 7 sub-apps and strictly keeps
  /// `asodya_logo.png` for `asodya`, `supports`, `profile`, and `admin`.
  svg,

  /// Renders the locked PNG asset sized for the requested dimension (48, 128,
  /// or 512 px) for the 7 sub-apps and `asodya_logo.png` for main portals.
  png,
}

/// Renders the locked official brand or app logo for an [AsodyaAppId].
///
/// Assets are loaded strictly from `package: 'asodya_ui'` under
/// `lib/presentation/assets/logos/`.
class AsodyaLogo extends StatelessWidget {
  /// Target Asodya application or portal.
  final AsodyaAppId app;

  /// Square width and height of the logo in logical pixels.
  final double size;

  /// Controls whether SVG or PNG assets are selected for the 7 sub-apps.
  ///
  /// Main Asodya portals (`asodya`, `supports`, `profile`, `admin`) always
  /// render the exact original `asodya_logo.png`.
  final AsodyaLogoFormat format;

  /// Optional explicit PNG resolution override (`48`, `128`, or `512` px) for
  /// sub-app raster rendering. When set, forces PNG rendering for sub-apps.
  final AsodyaLogoPngSize? pngSize;

  /// How the logo image is inscribed into the box.
  final BoxFit fit;

  /// Filter quality applied to raster PNG logos.
  final FilterQuality filterQuality;

  /// Custom accessibility label. Defaults to `<displayName> logo`.
  final String? semanticLabel;

  /// When `true`, omits the logo from the semantics tree.
  final bool excludeFromSemantics;

  /// Creates an [AsodyaLogo] widget for [app].
  const AsodyaLogo(
    this.app, {
    super.key,
    this.size = 32,
    this.format = AsodyaLogoFormat.auto,
    this.pngSize,
    this.fit = BoxFit.contain,
    this.filterQuality = FilterQuality.medium,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  });

  /// True when this configuration renders a vector [SvgPicture].
  bool get resolvesToSvg {
    if (app.usesMainAsodyaLogo || pngSize != null) {
      return false;
    }
    switch (format) {
      case AsodyaLogoFormat.svg:
        return true;
      case AsodyaLogoFormat.png:
        return false;
      case AsodyaLogoFormat.auto:
        return !app.hasEmbeddedSvgText;
    }
  }

  /// Exact package-relative asset path selected for this configuration.
  String get resolvedAssetPath {
    if (app.usesMainAsodyaLogo) {
      return AsodyaAppId.mainLogoAsset;
    }
    if (resolvesToSvg) {
      return app.svgAssetPath!;
    }
    final AsodyaLogoPngSize selectedSize =
        pngSize ?? AsodyaLogoPngSize.forLogicalSize(size);
    return app.pngAssetPath(selectedSize);
  }

  @override
  Widget build(BuildContext context) {
    final String effectiveLabel = semanticLabel ?? '${app.displayName} logo';

    if (resolvesToSvg) {
      return SvgPicture.asset(
        resolvedAssetPath,
        package: AsodyaAppId.packageName,
        width: size,
        height: size,
        fit: fit,
        semanticsLabel: excludeFromSemantics ? null : effectiveLabel,
        excludeFromSemantics: excludeFromSemantics,
      );
    }

    return Image.asset(
      resolvedAssetPath,
      package: AsodyaAppId.packageName,
      width: size,
      height: size,
      fit: fit,
      filterQuality: filterQuality,
      semanticLabel: excludeFromSemantics ? null : effectiveLabel,
      excludeFromSemantics: excludeFromSemantics,
    );
  }
}
