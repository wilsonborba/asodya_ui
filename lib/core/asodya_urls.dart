import 'package:flutter/foundation.dart';

import '../domain/models/asodya_app_id.dart';

/// Canonical non-secret URLs, routes, and platform helpers for Asodya shells,
/// avatars, and legal consent endpoints (`ASB.FINAL`, Rule 24).
abstract final class AsodyaUrls {
  /// Public API gateway base URL.
  static const String apiBaseUrl = 'https://api.asodya.com';

  /// Main Asodya hub base URL.
  static const String mainBaseUrl = 'https://asodya.com';

  /// Auth-first Profile portal base URL.
  static const String profileBaseUrl = 'https://profile.asodya.com';

  /// Auth-first Support portal base URL.
  static const String supportsBaseUrl = 'https://supports.asodya.com';

  /// Auth-first Admin portal base URL (`accessLevel == 1`).
  static const String adminBaseUrl = 'https://admin.asodya.com';

  /// Canonical public routes.
  static const String homePath = '/';
  static const String overviewPath = '/overview';
  static const String downloadsPath = '/downloads';
  static const String aboutPath = '/about';
  static const String privacyPolicyPath = '/privacy-policy';
  static const String termsOfServicePath = '/terms-of-service';
  static const String consentPath = '/consent';
  static const String statusPath = '/status';

  /// Canonical central `https://asodya.com` URI.
  static final Uri mainUri = Uri.parse(mainBaseUrl);

  /// Canonical central `https://asodya.com/about` URI.
  static final Uri aboutUri = Uri.parse('$mainBaseUrl$aboutPath');

  /// Canonical central `https://asodya.com/privacy-policy` URI.
  static final Uri privacyPolicyUri =
      Uri.parse('$mainBaseUrl$privacyPolicyPath');

  /// Canonical central `https://asodya.com/terms-of-service` URI.
  static final Uri termsOfServiceUri =
      Uri.parse('$mainBaseUrl$termsOfServicePath');

  /// Canonical central `https://asodya.com/consent` URI.
  static final Uri consentUri = Uri.parse('$mainBaseUrl$consentPath');

  /// Canonical central `https://asodya.com/status` URI.
  static final Uri statusUri = Uri.parse('$mainBaseUrl$statusPath');

  /// Canonical `https://profile.asodya.com` URI.
  static final Uri profileUri = Uri.parse(profileBaseUrl);

  /// Canonical `https://admin.asodya.com` URI.
  static final Uri adminUri = Uri.parse(adminBaseUrl);

  /// Builds the canonical Support portal URI (`https://supports.asodya.com`),
  /// adding `?app=<slug>` for sub-apps and omitting the query parameter for the
  /// main Asodya hub (`asodya`) and the Support portal itself (`supports`).
  static Uri supportUri({
    AsodyaAppId? app,
    String? appSlug,
  }) {
    final Uri base = Uri.parse(supportsBaseUrl);
    final String? normalizedSlug = appSlug?.trim().isNotEmpty == true
        ? appSlug!.trim().toLowerCase()
        : (app != null &&
                app != AsodyaAppId.supports &&
                app != AsodyaAppId.asodya
            ? app.slug
            : null);
    if (normalizedSlug == null ||
        normalizedSlug.isEmpty ||
        normalizedSlug == AsodyaAppId.asodya.slug ||
        normalizedSlug == AsodyaAppId.supports.slug) {
      return base;
    }
    return base.replace(
      queryParameters: <String, String>{'app': normalizedSlug},
    );
  }

  /// Builds the shared user avatar endpoint URI strictly under `/user/avatar/v1/`
  /// (`ASB.2`, never `/apps/profile/`).
  static Uri userAvatarUri(
    String userUuidId, {
    String baseUrl = apiBaseUrl,
  }) {
    final String trimmedUuid = userUuidId.trim();
    if (trimmedUuid.isEmpty) {
      throw ArgumentError.value(
        userUuidId,
        'userUuidId',
        'User UUID must not be empty.',
      );
    }
    final String normalizedBase = _normalizeBaseUrl(baseUrl);
    final String encodedUuid = Uri.encodeComponent(trimmedUuid);
    return Uri.parse('$normalizedBase/user/avatar/v1/$encodedUuid');
  }

  /// Resolves an explicit [avatarUrl] override (relative `/user/avatar/v1/...`
  /// or absolute `https://...`) against [baseUrl], falling back to the shared
  /// endpoint [userAvatarUri] for [userUuidId].
  static Uri? resolveUserAvatarUri(
    String userUuidId, {
    String? avatarUrl,
    String baseUrl = apiBaseUrl,
  }) {
    final String trimmedOverride = (avatarUrl ?? '').trim();
    if (trimmedOverride.isNotEmpty) {
      if (trimmedOverride.startsWith('/')) {
        final String normalizedBase = _normalizeBaseUrl(baseUrl);
        return Uri.parse('$normalizedBase$trimmedOverride');
      }
      return Uri.parse(trimmedOverride);
    }
    if (userUuidId.trim().isEmpty) {
      return null;
    }
    return userAvatarUri(userUuidId, baseUrl: baseUrl);
  }

  /// Builds `GET /apps/domain/v1/legal/status` on the public API gateway.
  static Uri legalStatusUri({String baseUrl = apiBaseUrl}) {
    final String normalizedBase = _normalizeBaseUrl(baseUrl);
    return Uri.parse('$normalizedBase/apps/domain/v1/legal/status');
  }

  /// Builds `POST /apps/domain/v1/legal/accept` on the public API gateway.
  static Uri legalAcceptUri({String baseUrl = apiBaseUrl}) {
    final String normalizedBase = _normalizeBaseUrl(baseUrl);
    return Uri.parse('$normalizedBase/apps/domain/v1/legal/accept');
  }

  /// Returns `true` when running on a supported native Asodya platform
  /// (Android, iOS, Linux, or macOS) and `false` on web (`AS3.NATIVE.01`).
  static bool isNativePlatform({
    TargetPlatform? platformOverride,
    bool? isWebOverride,
  }) {
    final bool runningOnWeb = isWebOverride ?? kIsWeb;
    if (runningOnWeb) {
      return false;
    }
    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    return platform == TargetPlatform.android ||
        platform == TargetPlatform.iOS ||
        platform == TargetPlatform.linux ||
        platform == TargetPlatform.macOS;
  }

  static String _normalizeBaseUrl(String baseUrl) {
    String trimmed = baseUrl.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
