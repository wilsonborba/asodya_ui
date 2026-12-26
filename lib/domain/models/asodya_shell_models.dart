import 'package:flutter/widgets.dart';

import 'asodya_cyber3d_catalog.dart';
import '../../presentation/icons/asodya_icon_data.dart';

/// Callback invoked when a shell or component navigates to an external URI.
typedef AsodyaUriCallback = void Function(Uri uri);

/// Callback invoked when a shell or component navigates to an in-app route.
typedef AsodyaRouteCallback = void Function(String route);

/// Canonical top-bar destinations for [AsodyaPublicShell] (`AS3.NAV.VOCAB`).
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

/// Authenticated user summary consumed by shells and [AsodyaUserAvatar].
@immutable
class AsodyaUserProfile {
  const AsodyaUserProfile({
    required this.userUuidId,
    this.displayName,
    this.email,
    this.accessLevel = 0,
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

  /// Optional explicit avatar URL override. When omitted, resolves strictly to
  /// `https://api.asodya.com/user/avatar/v1/{userUuidId}`.
  final String? avatarUrlOverride;

  /// Optional HTTP headers forwarded when fetching the user's avatar image.
  final Map<String, String>? avatarHeaders;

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
        other.avatarUrlOverride == avatarUrlOverride;
  }

  @override
  int get hashCode => Object.hash(
        userUuidId,
        displayName,
        email,
        accessLevel,
        avatarUrlOverride,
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

/// Optional sub-tab shown beneath the top bar on routed pages such as
/// `/overview` (`Apps | Design | Architecture | Workflow | API`).
@immutable
class AsodyaPublicSubTab {
  const AsodyaPublicSubTab({
    required this.id,
    required this.label,
    required this.route,
    this.icon,
  });

  final String id;
  final String label;
  final String route;
  final AsodyaIconData? icon;
}

/// Navigation item rendered in [AsodyaWorkspaceShell] sidebars, rails, drawers,
/// and mobile bottom navigation bars.
@immutable
class AsodyaWorkspaceNavItem {
  const AsodyaWorkspaceNavItem({
    required this.id,
    required this.label,
    required this.icon,
    this.route,
    this.externalUri,
    this.badgeLabel,
    this.showInMobileBottomBar = true,
    this.tooltip,
  });

  /// Stable identifier used to match [AsodyaWorkspaceShell.activeItemId].
  final String id;

  /// Visible navigation label.
  final String label;

  /// Compiled Adobe Spectrum 2 workflow icon.
  final AsodyaIconData icon;

  /// Optional in-app route target.
  final String? route;

  /// Optional external URI target.
  final Uri? externalUri;

  /// Optional compact trailing count or status label.
  final String? badgeLabel;

  /// Whether this item may appear in the mobile bottom bar (up to 5 items).
  final bool showInMobileBottomBar;

  /// Optional tooltip override when the rail is collapsed.
  final String? tooltip;
}

/// Footer destination link rendered by [AsodyaFooter].
@immutable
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
}

/// One concise value step inside [AsodyaNativeOnboarding] (`AS3.NATIVE.01`).
@immutable
class AsodyaOnboardingStep {
  const AsodyaOnboardingStep({
    required this.title,
    required this.description,
    this.visualState,
    this.icon,
    this.visual,
    this.badgeLabel,
  });

  /// Short step headline.
  final String title;

  /// Concise value explanation.
  final String description;

  /// Optional 3D state visual resolved via [AsodyaCyber3dCatalog].
  final AsodyaVisualState? visualState;

  /// Optional 2D workflow icon fallback or minimal-mode icon.
  final AsodyaIconData? icon;

  /// Optional custom visual widget replacing default artwork.
  final Widget? visual;

  /// Optional short category or step badge label.
  final String? badgeLabel;
}
