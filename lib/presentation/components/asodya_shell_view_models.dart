import 'package:flutter/widgets.dart';

import '../../domain/models/asodya_cyber3d_catalog.dart';
import '../icons/asodya_icon_data.dart';

/// Presentation view-model for a sub-tab shown beneath the public top bar on
/// routed pages such as `/overview` (`Apps | Design | Architecture | Workflow | API`).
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

/// Presentation view-model for a navigation destination rendered in
/// [AsodyaWorkspaceShell] sidebars, rails, drawers, and mobile bottom bars.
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

/// Grouped sidebar section rendered inside [AsodyaWorkspaceShell] when
/// [AsodyaWorkspaceShell.sidebarSections] is supplied.
@immutable
class AsodyaSidebarSection {
  const AsodyaSidebarSection({
    required this.id,
    required this.items,
    this.title,
  });

  /// Stable identifier for keys and tests.
  final String id;

  /// Optional uppercase group label displayed above [items].
  final String? title;

  /// Navigation entries inside this group.
  final List<AsodyaWorkspaceNavItem> items;
}

/// Filter option descriptor for [AsodyaFilterBar].
@immutable
class AsodyaFilterOption<T> {
  const AsodyaFilterOption({
    required this.value,
    required this.label,
    this.count,
  });

  final T value;
  final String label;
  final int? count;
}

/// Presentation view-model for one concise value step inside
/// [AsodyaNativeOnboarding] (`AS3.NATIVE.01`).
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
