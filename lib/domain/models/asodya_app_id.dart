/// Supported raster export sizes for locked sub-app PNG logo assets.
enum AsodyaLogoPngSize {
  /// 48 x 48 px locked PNG export.
  px48(48),

  /// 128 x 128 px locked PNG export.
  px128(128),

  /// 512 x 512 px locked PNG export.
  px512(512);

  /// Pixel width and height of the exported PNG asset.
  final int pixels;

  const AsodyaLogoPngSize(this.pixels);

  /// Chooses the smallest locked PNG asset that stays sharp at [logicalSize].
  static AsodyaLogoPngSize forLogicalSize(double logicalSize) {
    if (logicalSize <= 32) {
      return AsodyaLogoPngSize.px48;
    }
    if (logicalSize <= 96) {
      return AsodyaLogoPngSize.px128;
    }
    return AsodyaLogoPngSize.px512;
  }
}

/// Canonical registry of Asodya applications, portals, subdomains, and locked
/// brand/app logo assets (`AS3.LOGO.DETERMINISTIC.v2`).
///
/// Sub-app display names never carry an `Asodya` prefix.
/// The exact original `asodya_logo.png` is strictly used for `asodya`,
/// `supports`, `profile`, and `admin`. The 7 sub-apps resolve strictly to
/// their deterministic `L1` Extruded Asodya Cube Mark pure-vector SVG and
/// sized PNG exports (`48`, `128`, `512` px).
enum AsodyaAppId {
  /// Main Asodya hub (`asodya.com`).
  asodya(
    slug: 'asodya',
    displayName: 'Asodya',
    subdomain: 'asodya.com',
    usesMainAsodyaLogo: true,
    hasEmbeddedSvgText: false,
  ),

  /// Tasks productivity application (`tasks.asodya.com`).
  tasks(
    slug: 'tasks',
    displayName: 'Tasks',
    subdomain: 'tasks.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Annotations notes and drawing application (`annotations.asodya.com`).
  annotations(
    slug: 'annotations',
    displayName: 'Annotations',
    subdomain: 'annotations.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Certifications study and exam application (`certifications.asodya.com`).
  certifications(
    slug: 'certifications',
    displayName: 'Certifications',
    subdomain: 'certifications.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Cortex AI assistant application (`cortex.asodya.com`).
  cortex(
    slug: 'cortex',
    displayName: 'Cortex',
    subdomain: 'cortex.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Reports analytics and statistics application (`reports.asodya.com`).
  reports(
    slug: 'reports',
    displayName: 'Reports',
    subdomain: 'reports.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Parallax comparison application (`parallax.asodya.com`).
  parallax(
    slug: 'parallax',
    displayName: 'Parallax',
    subdomain: 'parallax.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Oryzelo ranking application (`oryzelo.asodya.com`).
  oryzelo(
    slug: 'oryzelo',
    displayName: 'Oryzelo',
    subdomain: 'oryzelo.asodya.com',
    usesMainAsodyaLogo: false,
    hasEmbeddedSvgText: false,
  ),

  /// Authenticated Support portal (`supports.asodya.com`).
  supports(
    slug: 'supports',
    displayName: 'Support',
    subdomain: 'supports.asodya.com',
    usesMainAsodyaLogo: true,
    hasEmbeddedSvgText: false,
  ),

  /// Authenticated Profile portal (`profile.asodya.com`).
  profile(
    slug: 'profile',
    displayName: 'Profile',
    subdomain: 'profile.asodya.com',
    usesMainAsodyaLogo: true,
    hasEmbeddedSvgText: false,
  ),

  /// Authenticated Admin portal (`admin.asodya.com`).
  admin(
    slug: 'admin',
    displayName: 'Admin',
    subdomain: 'admin.asodya.com',
    usesMainAsodyaLogo: true,
    hasEmbeddedSvgText: false,
  );

  /// Dart package name hosting the bundled logo assets.
  static const String packageName = 'asodya_ui';

  /// Base directory for locked logo assets inside `asodya_ui` (Rule 22).
  static const String assetDirectory = 'lib/presentation/assets/logos';

  /// Asset path of the exact original Asodya main logo.
  static const String mainLogoAsset = '$assetDirectory/asodya_logo.png';

  /// Canonical lowercase URL/storage slug.
  final String slug;

  /// Canonical user-facing display name (never prefixed with `Asodya` on
  /// sub-apps).
  final String displayName;

  /// Canonical public host / subdomain.
  final String subdomain;

  /// True when this app or portal strictly uses the exact original
  /// `asodya_logo.png`.
  final bool usesMainAsodyaLogo;

  /// True when the locked SVG contains `<text>` elements whose exact glyph
  /// appearance is pre-rendered in the locked PNG exports.
  final bool hasEmbeddedSvgText;

  const AsodyaAppId({
    required this.slug,
    required this.displayName,
    required this.subdomain,
    required this.usesMainAsodyaLogo,
    required this.hasEmbeddedSvgText,
  });

  /// Canonical HTTPS base URL for this application or portal.
  String get baseUrl => 'https://$subdomain';

  /// Canonical HTTPS [Uri] for this application or portal.
  Uri get uri => Uri.https(subdomain);

  /// True for the 7 sub-apps with locked custom SVG and PNG exports.
  bool get hasSvgLogo => !usesMainAsodyaLogo;

  /// Locked SVG asset path for sub-apps, or `null` for apps/portals that
  /// strictly use [mainLogoAsset].
  String? get svgAssetPath =>
      usesMainAsodyaLogo ? null : '$assetDirectory/$slug.svg';

  /// Resolves the locked PNG asset path for [size].
  ///
  /// For [asodya], [supports], [profile], and [admin], this always resolves to
  /// [mainLogoAsset].
  String pngAssetPath([AsodyaLogoPngSize size = AsodyaLogoPngSize.px128]) {
    if (usesMainAsodyaLogo) {
      return mainLogoAsset;
    }
    return '$assetDirectory/${slug}_${size.pixels}.png';
  }

  /// Resolves the best locked PNG asset path for a given [logicalSize].
  String pngAssetPathForSize(double logicalSize) =>
      pngAssetPath(AsodyaLogoPngSize.forLogicalSize(logicalSize));

  /// Primary asset path: locked SVG for the 7 sub-apps, [mainLogoAsset] for
  /// `asodya`, `supports`, `profile`, and `admin`.
  String get primaryAssetPath => svgAssetPath ?? mainLogoAsset;

  /// Looks up an [AsodyaAppId] by its canonical [slug] (case-insensitive).
  static AsodyaAppId? fromSlug(String slug) {
    final String normalized = slug.trim().toLowerCase();
    for (final AsodyaAppId app in AsodyaAppId.values) {
      if (app.slug == normalized) {
        return app;
      }
    }
    return null;
  }
}
