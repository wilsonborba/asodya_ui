/// Callback invoked when a shell or component navigates to an external URI.
typedef AsodyaUriCallback = void Function(Uri uri);

/// Callback invoked when a shell or component navigates to an in-app route.
typedef AsodyaRouteCallback = void Function(String route);

/// Canonical top-bar destinations for public Asodya web shells (`AS3.NAV.VOCAB`).
enum AsodyaPublicNavDestination {
  /// Root route `/` reached by tapping the app logo lockup (never a word tab).
  home,

  /// Dedicated `/overview` route.
  overview,

  /// Conditional `/downloads` route shown only when native packages exist.
  downloads,

  /// Central `https://asodya.com/about` route.
  about,

  /// Direct redirect to `https://supports.asodya.com` (`ASB.FINAL`).
  contact,
}

/// Pure domain summary of an authenticated Asodya account.
class AsodyaUserProfile {
  const AsodyaUserProfile({
    required this.userUuidId,
    this.displayName,
    this.email,
    this.accessLevel = 0,
    this.avatarUrl,
    this.avatarUrlOverride,
    this.avatarHeaders,
  });

  /// Canonical account UUID (`user_uuid_id`, Rule 25).
  final String userUuidId;

  /// Optional display name shown in menus and used for initials fallback.
  final String? displayName;

  /// Optional email address shown in account menus and fallback initials.
  final String? email;

  /// Role access level. Strictly `1` grants Admin portal visibility (`ASB.4`).
  final int accessLevel;

  /// Versioned or explicit avatar URL (for example `/user/avatar/v1/{id}?v={ref}`).
  final String? avatarUrl;

  /// Backward-compatible alias for [avatarUrl]. When both [avatarUrl] and
  /// [avatarUrlOverride] are omitted, resolves strictly to
  /// `https://api.asodya.com/user/avatar/v1/{userUuidId}`.
  final String? avatarUrlOverride;

  /// Optional HTTP headers forwarded when fetching the user's avatar image.
  final Map<String, String>? avatarHeaders;

  /// Effective avatar URL override preferring [avatarUrl] over
  /// [avatarUrlOverride].
  String? get effectiveAvatarUrl {
    final String? direct = avatarUrl?.trim();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }
    final String? legacy = avatarUrlOverride?.trim();
    if (legacy != null && legacy.isNotEmpty) {
      return legacy;
    }
    return null;
  }

  /// True strictly when [accessLevel] equals `1`.
  bool get isAdmin => accessLevel == 1;

  /// Computes up to two uppercase fallback initials from [displayName] or
  /// [email]. Returns an empty string when neither contains characters.
  String get initials => computeAsodyaInitials(
        displayName: displayName,
        email: email,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaUserProfile &&
        other.userUuidId == userUuidId &&
        other.displayName == displayName &&
        other.email == email &&
        other.accessLevel == accessLevel &&
        other.effectiveAvatarUrl == effectiveAvatarUrl;
  }

  @override
  int get hashCode => Object.hash(
        userUuidId,
        displayName,
        email,
        accessLevel,
        effectiveAvatarUrl,
      );
}

/// Computes up to two uppercase initials for avatar fallbacks.
String computeAsodyaInitials({
  String? displayName,
  String? email,
}) {
  final String cleanedName = (displayName ?? '').trim();
  if (cleanedName.isNotEmpty) {
    final List<String> parts = cleanedName
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    if (parts.length == 1) {
      final String word = parts.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
  }
  final String cleanedEmail = (email ?? '').trim();
  if (cleanedEmail.isNotEmpty) {
    final String local = cleanedEmail.split('@').first.trim();
    if (local.isNotEmpty) {
      return (local.length >= 2 ? local.substring(0, 2) : local).toUpperCase();
    }
  }
  return '';
}

/// Pure domain footer link descriptor consumed by presentation footers.
class AsodyaFooterLink {
  const AsodyaFooterLink({
    required this.id,
    required this.label,
    this.uri,
    this.route,
  });

  final String id;
  final String label;
  final Uri? uri;
  final String? route;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaFooterLink &&
        other.id == id &&
        other.label == label &&
        other.uri == uri &&
        other.route == route;
  }

  @override
  int get hashCode => Object.hash(id, label, uri, route);
}
