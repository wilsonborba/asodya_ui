import 'package:flutter/material.dart';

import '../../core/asodya_urls.dart';
import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../../domain/models/asodya_app_id.dart';
import '../../domain/models/asodya_shell_models.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icon_data.dart';
import '../icons/asodya_icons.dart';
import 'asodya_badge.dart';
import 'asodya_button.dart';
import 'asodya_logo.dart';
import 'asodya_shell_view_models.dart';
import 'asodya_truncated_text.dart';
import 'asodya_user_avatar.dart';
import 'asodya_version_label.dart';

/// Responsive authenticated workspace chrome for both Auth-First portals
/// (`supports`, `profile`, `admin` with no landing page) and Hybrid Asodya
/// applications.
///
/// Layout behavior (`AS3.RULE.01`, `AS3.RULE.02`, `R03`, `X05`):
/// - Desktop (`>= 1024px`): Persistent collapsible left sidebar (`248px`
///   expanded <-> `68px` rail), workspace top bar, optional parallel
///   [secondaryPane], and sidebar footer [AsodyaVersionLabel].
/// - Tablet (`600px - 1023px`): Adaptive `68px` left rail + full labeled slide
///   drawer toggle.
/// - Mobile (`< 600px`): Clean `52px` top header, slide drawer with `X` close
///   button, and optional bottom navigation bar respecting `SafeArea`.
/// - Ecosystem shortcuts: `Profile` (`https://profile.asodya.com`), `Support`
///   (`https://supports.asodya.com?app=<slug>`), and `Admin`
///   (`https://admin.asodya.com`) strictly gated to `accessLevel == 1`.
class AsodyaWorkspaceShell extends StatefulWidget {
  const AsodyaWorkspaceShell({
    super.key,
    required this.app,
    required this.items,
    required this.activeItemId,
    required this.body,
    required this.version,
    required this.deployedAt,
    this.user,
    this.accessLevel,
    this.title,
    this.leadingBreadcrumb,
    this.topBarActions = const <Widget>[],
    this.sidebarHeaderExtra,
    this.secondaryPane,
    this.secondaryPaneWidth = 320.0,
    this.initialCollapsed = false,
    this.showMobileBottomBar = true,
    this.showThemeToggle = true,
    this.showEcosystemShortcuts = true,
    this.apiBaseUrl = AsodyaUrls.apiBaseUrl,
    this.avatarImageProviderOverride,
    this.onSelectItem,
    this.onNavigateRoute,
    this.onOpenUri,
    this.onLogoTap,
    this.onProfileTap,
    this.onSupportTap,
    this.onAdminTap,
    this.onToggleTheme,
    this.onSignOut,
    this.onSignIn,
  });

  static const double expandedSidebarWidth = 248.0;
  static const double collapsedRailWidth = 68.0;

  static const Key sidebarKey =
      ValueKey<String>('asodya_workspace_shell_sidebar');
  static const Key sidebarToggleKey =
      ValueKey<String>('asodya_workspace_shell_sidebar_toggle');
  static const Key tabletRailKey =
      ValueKey<String>('asodya_workspace_shell_tablet_rail');
  static const Key mobileBottomBarKey =
      ValueKey<String>('asodya_workspace_shell_mobile_bottom_bar');
  static const Key mobileDrawerButtonKey =
      ValueKey<String>('asodya_workspace_shell_drawer_button');
  static const Key mobileDrawerKey =
      ValueKey<String>('asodya_workspace_shell_drawer');
  static const Key mobileDrawerCloseKey =
      ValueKey<String>('asodya_workspace_shell_drawer_close');
  static const Key profileShortcutKey =
      ValueKey<String>('asodya_workspace_shell_profile_shortcut');
  static const Key supportShortcutKey =
      ValueKey<String>('asodya_workspace_shell_support_shortcut');
  static const Key adminShortcutKey =
      ValueKey<String>('asodya_workspace_shell_admin_shortcut');
  static const Key drawerProfileShortcutKey =
      ValueKey<String>('asodya_workspace_shell_drawer_profile_shortcut');
  static const Key drawerSupportShortcutKey =
      ValueKey<String>('asodya_workspace_shell_drawer_support_shortcut');
  static const Key drawerAdminShortcutKey =
      ValueKey<String>('asodya_workspace_shell_drawer_admin_shortcut');
  static const Key versionLabelKey =
      ValueKey<String>('asodya_workspace_shell_version_label');
  static const Key drawerVersionLabelKey =
      ValueKey<String>('asodya_workspace_shell_drawer_version_label');
  static const Key secondaryPaneKey =
      ValueKey<String>('asodya_workspace_shell_secondary_pane');

  static Key navItemKey(String id) =>
      ValueKey<String>('asodya_workspace_shell_nav_$id');

  static Key bottomNavItemKey(String id) =>
      ValueKey<String>('asodya_workspace_shell_bottom_nav_$id');

  final AsodyaAppId app;
  final List<AsodyaWorkspaceNavItem> items;
  final String activeItemId;
  final Widget body;
  final String version;
  final DateTime deployedAt;
  final AsodyaUserProfile? user;

  /// Explicit access level override. When null, reads [user]?.accessLevel.
  /// Admin portal navigation is rendered strictly when this resolves to `1`.
  final int? accessLevel;

  final String? title;
  final Widget? leadingBreadcrumb;
  final List<Widget> topBarActions;
  final Widget? sidebarHeaderExtra;
  final Widget? secondaryPane;
  final double secondaryPaneWidth;
  final bool initialCollapsed;
  final bool showMobileBottomBar;
  final bool showThemeToggle;
  final bool showEcosystemShortcuts;
  final String apiBaseUrl;
  final ImageProvider? avatarImageProviderOverride;
  final ValueChanged<AsodyaWorkspaceNavItem>? onSelectItem;
  final AsodyaRouteCallback? onNavigateRoute;
  final AsodyaUriCallback? onOpenUri;
  final VoidCallback? onLogoTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSupportTap;
  final VoidCallback? onAdminTap;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onSignOut;
  final VoidCallback? onSignIn;

  /// Effective user access level (`1` = admin).
  int get effectiveAccessLevel => accessLevel ?? user?.accessLevel ?? 0;

  /// True strictly when [effectiveAccessLevel] equals `1`.
  bool get canShowAdmin => effectiveAccessLevel == 1;

  /// Canonical Support portal URI prefilled with `?app=<slug>` when applicable.
  Uri get resolvedSupportUri => AsodyaUrls.supportUri(app: app);

  @override
  State<AsodyaWorkspaceShell> createState() => _AsodyaWorkspaceShellState();
}

class _AsodyaWorkspaceShellState extends State<AsodyaWorkspaceShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late bool _collapsed = widget.initialCollapsed;

  void _handleItemTap(
    AsodyaWorkspaceNavItem item, {
    bool closeDrawer = false,
  }) {
    if (closeDrawer) {
      Navigator.of(context).maybePop();
    }
    widget.onSelectItem?.call(item);
    if (item.route != null) {
      widget.onNavigateRoute?.call(item.route!);
    } else if (item.externalUri != null) {
      widget.onOpenUri?.call(item.externalUri!);
    }
  }

  void _handleProfileTap({bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).maybePop();
    }
    if (widget.onProfileTap != null) {
      widget.onProfileTap!();
    } else {
      widget.onOpenUri?.call(AsodyaUrls.profileUri);
    }
  }

  void _handleSupportTap({bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).maybePop();
    }
    if (widget.onSupportTap != null) {
      widget.onSupportTap!();
    } else {
      widget.onOpenUri?.call(widget.resolvedSupportUri);
    }
  }

  void _handleAdminTap({bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).maybePop();
    }
    if (widget.onAdminTap != null) {
      widget.onAdminTap!();
    } else {
      widget.onOpenUri?.call(AsodyaUrls.adminUri);
    }
  }

  List<AsodyaWorkspaceNavItem> get _mobileBottomItems {
    return widget.items
        .where((AsodyaWorkspaceNavItem item) => item.showInMobileBottomBar)
        .take(5)
        .toList();
  }

  Widget _buildSidebar({
    required BuildContext context,
    required AsodyaThemeExtension ext,
    required bool compact,
    required bool allowCollapseToggle,
    required bool closeDrawerOnTap,
    Key? containerKey,
  }) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double targetWidth = compact
        ? AsodyaWorkspaceShell.collapsedRailWidth
        : AsodyaWorkspaceShell.expandedSidebarWidth;

    return AnimatedContainer(
      key: containerKey,
      duration: ext.motion.effectiveNormal,
      curve: ext.motion.standardCurve,
      width: targetWidth,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(right: BorderSide(color: tokens.border)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints sidebarConstraints) {
          final bool renderCompact =
              compact || sidebarConstraints.maxWidth < 168.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Sidebar brand header.
              Container(
                height: AsodyaSpacing.topBarHeight,
                padding: EdgeInsets.symmetric(
                  horizontal:
                      renderCompact ? AsodyaSpacing.sm : AsodyaSpacing.md,
                ),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: tokens.border)),
                ),
                child: Row(
                  mainAxisAlignment: renderCompact
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: InkWell(
                        onTap: widget.onLogoTap ??
                            () => widget.onNavigateRoute
                                ?.call(AsodyaUrls.homePath),
                        borderRadius: AsodyaRadius.controlBorder,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AsodyaLogo(widget.app, size: 26),
                              if (!renderCompact) ...<Widget>[
                                const SizedBox(width: AsodyaSpacing.sm),
                                Flexible(
                                  child: AsodyaTruncatedText(
                                    widget.app.displayName,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: tokens.inkPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (allowCollapseToggle && !renderCompact)
                      _RailIconButton(
                        key: AsodyaWorkspaceShell.sidebarToggleKey,
                        icon: AsodyaIcons.chevronLeft,
                        tooltip: 'Collapse sidebar',
                        onPressed: () => setState(() => _collapsed = true),
                      ),
                  ],
                ),
              ),
              if (allowCollapseToggle && renderCompact)
                Padding(
                  padding: const EdgeInsets.only(top: AsodyaSpacing.sm),
                  child: Center(
                    child: _RailIconButton(
                      key: AsodyaWorkspaceShell.sidebarToggleKey,
                      icon: AsodyaIcons.chevronRight,
                      tooltip: 'Expand sidebar',
                      onPressed: () => setState(() => _collapsed = false),
                    ),
                  ),
                ),
              if (!renderCompact && widget.sidebarHeaderExtra != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AsodyaSpacing.md,
                    AsodyaSpacing.md,
                    AsodyaSpacing.md,
                    0,
                  ),
                  child: widget.sidebarHeaderExtra!,
                ),
              // Primary workspace navigation items (scrollable so items never crush).
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AsodyaSpacing.sm),
                  children: <Widget>[
                    for (final AsodyaWorkspaceNavItem item in widget.items)
                      _WorkspaceNavRow(
                        key: AsodyaWorkspaceShell.navItemKey(item.id),
                        icon: item.icon,
                        label: item.label,
                        tooltip: item.tooltip ?? item.label,
                        badgeLabel: item.badgeLabel,
                        active: widget.activeItemId == item.id,
                        compact: renderCompact,
                        onTap: () => _handleItemTap(
                          item,
                          closeDrawer: closeDrawerOnTap,
                        ),
                      ),
                  ],
                ),
              ),
              // Built-in ecosystem shortcuts: Profile, Support, Admin (accessLevel == 1).
              if (widget.showEcosystemShortcuts) ...<Widget>[
                Divider(height: 1, color: tokens.border),
                Padding(
                  padding: const EdgeInsets.all(AsodyaSpacing.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _WorkspaceNavRow(
                        key: AsodyaWorkspaceShell.profileShortcutKey,
                        icon: AsodyaIcons.user,
                        label: 'Profile',
                        tooltip: 'Profile',
                        active: widget.app == AsodyaAppId.profile &&
                            widget.activeItemId == 'profile',
                        compact: renderCompact,
                        onTap: () =>
                            _handleProfileTap(closeDrawer: closeDrawerOnTap),
                      ),
                      _WorkspaceNavRow(
                        key: AsodyaWorkspaceShell.supportShortcutKey,
                        icon: AsodyaIcons.support,
                        label: 'Support',
                        tooltip: 'Support',
                        active: widget.app == AsodyaAppId.supports &&
                            widget.activeItemId == 'support',
                        compact: renderCompact,
                        onTap: () =>
                            _handleSupportTap(closeDrawer: closeDrawerOnTap),
                      ),
                      if (widget.canShowAdmin)
                        _WorkspaceNavRow(
                          key: AsodyaWorkspaceShell.adminShortcutKey,
                          icon: AsodyaIcons.shield,
                          label: 'Admin',
                          tooltip: 'Admin',
                          active: widget.app == AsodyaAppId.admin &&
                              widget.activeItemId == 'admin',
                          compact: renderCompact,
                          onTap: () =>
                              _handleAdminTap(closeDrawer: closeDrawerOnTap),
                        ),
                    ],
                  ),
                ),
              ],
              // Version footer (Rule 29 single-line display).
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      renderCompact ? AsodyaSpacing.xs : AsodyaSpacing.md,
                  vertical: AsodyaSpacing.sm,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: tokens.border)),
                ),
                alignment:
                    renderCompact ? Alignment.center : Alignment.centerLeft,
                child: renderCompact
                    ? Tooltip(
                        message: formatAsodyaVersionLabel(
                          version: widget.version,
                          deployedAt: widget.deployedAt,
                        ),
                        child: AsodyaIcon(
                          AsodyaIcons.info,
                          size: 16,
                          color: tokens.inkMuted,
                          semanticLabel: formatAsodyaVersionLabel(
                            version: widget.version,
                            deployedAt: widget.deployedAt,
                          ),
                        ),
                      )
                    : AsodyaVersionLabel(
                        key: AsodyaWorkspaceShell.versionLabelKey,
                        version: widget.version,
                        deployedAt: widget.deployedAt,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AsodyaThemeExtension ext) {
    final AsodyaColorTokens tokens = ext.colors;
    return Drawer(
      key: AsodyaWorkspaceShell.mobileDrawerKey,
      backgroundColor: tokens.surfaceL1,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              height: AsodyaSpacing.mobileHeaderHeight,
              padding: const EdgeInsets.symmetric(horizontal: AsodyaSpacing.md),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AsodyaLogo(widget.app, size: 24),
                      const SizedBox(width: AsodyaSpacing.sm),
                      Text(
                        widget.app.displayName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: tokens.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  _RailIconButton(
                    key: AsodyaWorkspaceShell.mobileDrawerCloseKey,
                    icon: AsodyaIcons.close,
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AsodyaSpacing.sm),
                children: <Widget>[
                  for (final AsodyaWorkspaceNavItem item in widget.items)
                    _WorkspaceNavRow(
                      icon: item.icon,
                      label: item.label,
                      tooltip: item.tooltip ?? item.label,
                      badgeLabel: item.badgeLabel,
                      active: widget.activeItemId == item.id,
                      compact: false,
                      onTap: () => _handleItemTap(item, closeDrawer: true),
                    ),
                  if (widget.showEcosystemShortcuts) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AsodyaSpacing.sm,
                      ),
                      child: Divider(height: 1, color: tokens.border),
                    ),
                    _WorkspaceNavRow(
                      key: AsodyaWorkspaceShell.drawerProfileShortcutKey,
                      icon: AsodyaIcons.user,
                      label: 'Profile',
                      tooltip: 'Profile',
                      active: false,
                      compact: false,
                      onTap: () => _handleProfileTap(closeDrawer: true),
                    ),
                    _WorkspaceNavRow(
                      key: AsodyaWorkspaceShell.drawerSupportShortcutKey,
                      icon: AsodyaIcons.support,
                      label: 'Support',
                      tooltip: 'Support',
                      active: false,
                      compact: false,
                      onTap: () => _handleSupportTap(closeDrawer: true),
                    ),
                    if (widget.canShowAdmin)
                      _WorkspaceNavRow(
                        key: AsodyaWorkspaceShell.drawerAdminShortcutKey,
                        icon: AsodyaIcons.shield,
                        label: 'Admin',
                        tooltip: 'Admin',
                        active: false,
                        compact: false,
                        onTap: () => _handleAdminTap(closeDrawer: true),
                      ),
                  ],
                  if (widget.showThemeToggle &&
                      widget.onToggleTheme != null) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AsodyaSpacing.sm,
                      ),
                      child: Divider(height: 1, color: tokens.border),
                    ),
                    _WorkspaceNavRow(
                      icon: ext.isDark ? AsodyaIcons.sun : AsodyaIcons.moon,
                      label: ext.isDark ? 'Light Mode' : 'Dark Mode',
                      tooltip: ext.isDark ? 'Light Mode' : 'Dark Mode',
                      active: false,
                      compact: false,
                      onTap: () {
                        Navigator.of(context).maybePop();
                        widget.onToggleTheme?.call();
                      },
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AsodyaSpacing.md),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tokens.border)),
              ),
              child: AsodyaVersionLabel(
                key: AsodyaWorkspaceShell.drawerVersionLabelKey,
                version: widget.version,
                deployedAt: widget.deployedAt,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    AsodyaThemeExtension ext,
    bool isDesktop,
    bool isMobile,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double barHeight = isMobile
        ? AsodyaSpacing.mobileHeaderHeight
        : AsodyaSpacing.topBarHeight;

    return Container(
      height: barHeight,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AsodyaSpacing.md : AsodyaSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: Row(
        children: <Widget>[
          if (!isDesktop) ...<Widget>[
            _RailIconButton(
              key: AsodyaWorkspaceShell.mobileDrawerButtonKey,
              icon: AsodyaIcons.menu,
              tooltip: 'Open workspace menu',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: AsodyaSpacing.sm),
          ],
          if (isMobile) ...<Widget>[
            AsodyaLogo(widget.app, size: 22),
            const SizedBox(width: AsodyaSpacing.sm),
          ],
          Expanded(
            child: widget.leadingBreadcrumb ??
                AsodyaTruncatedText(
                  widget.title ?? widget.app.displayName,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
          if (widget.topBarActions.isNotEmpty) ...<Widget>[
            ...widget.topBarActions,
            const SizedBox(width: AsodyaSpacing.sm),
          ],
          if (!isMobile &&
              widget.showThemeToggle &&
              widget.onToggleTheme != null) ...<Widget>[
            _RailIconButton(
              icon: ext.isDark ? AsodyaIcons.sun : AsodyaIcons.moon,
              tooltip: ext.isDark
                  ? 'Switch to Light Mode'
                  : 'Switch to Dark Mode',
              onPressed: widget.onToggleTheme!,
            ),
            const SizedBox(width: AsodyaSpacing.sm),
          ],
          if (widget.user != null)
            AsodyaUserAvatar.fromProfile(
              widget.user!,
              app: widget.app,
              accessLevelOverride: widget.effectiveAccessLevel,
              size: isMobile ? 30 : 34,
              apiBaseUrl: widget.apiBaseUrl,
              imageProviderOverride: widget.avatarImageProviderOverride,
              showAdminLink: widget.canShowAdmin,
              onOpenUri: widget.onOpenUri,
              onProfileTap: widget.onProfileTap,
              onSupportTap: widget.onSupportTap,
              onAdminTap: widget.onAdminTap,
              onToggleTheme: widget.onToggleTheme,
              onSignOut: widget.onSignOut,
            )
          else if (widget.onSignIn != null)
            AsodyaButton(
              label: 'Sign In',
              size: AsodyaButtonSize.small,
              variant: AsodyaButtonVariant.primary,
              onPressed: widget.onSignIn,
            ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomBar(
    BuildContext context,
    AsodyaThemeExtension ext,
    List<AsodyaWorkspaceNavItem> bottomItems,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    return Container(
      key: AsodyaWorkspaceShell.mobileBottomBarKey,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: <Widget>[
              for (final AsodyaWorkspaceNavItem item in bottomItems)
                Expanded(
                  child: _MobileBottomBarItem(
                    key: AsodyaWorkspaceShell.bottomNavItemKey(item.id),
                    item: item,
                    active: widget.activeItemId == item.id,
                    onTap: () => _handleItemTap(item),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool isDesktop = AsodyaSpacing.isDesktop(width);
        final bool isTablet = AsodyaSpacing.isTablet(width);
        final bool isMobile = AsodyaSpacing.isMobile(width);
        final List<AsodyaWorkspaceNavItem> bottomItems = _mobileBottomItems;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: tokens.canvas,
          drawer: isDesktop ? null : _buildDrawer(context, ext),
          bottomNavigationBar: isMobile &&
                  widget.showMobileBottomBar &&
                  bottomItems.length >= 2
              ? _buildMobileBottomBar(context, ext, bottomItems)
              : null,
          body: SafeArea(
            bottom: false,
            child: Row(
              children: <Widget>[
                if (isDesktop)
                  _buildSidebar(
                    context: context,
                    ext: ext,
                    compact: _collapsed,
                    allowCollapseToggle: true,
                    closeDrawerOnTap: false,
                    containerKey: AsodyaWorkspaceShell.sidebarKey,
                  )
                else if (isTablet)
                  _buildSidebar(
                    context: context,
                    ext: ext,
                    compact: true,
                    allowCollapseToggle: false,
                    closeDrawerOnTap: false,
                    containerKey: AsodyaWorkspaceShell.tabletRailKey,
                  ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      _buildTopBar(context, ext, isDesktop, isMobile),
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            Expanded(child: widget.body),
                            if (isDesktop && widget.secondaryPane != null)
                              Container(
                                key: AsodyaWorkspaceShell.secondaryPaneKey,
                                width: widget.secondaryPaneWidth,
                                decoration: BoxDecoration(
                                  color: tokens.surfaceL1,
                                  border: Border(
                                    left: BorderSide(color: tokens.border),
                                  ),
                                ),
                                child: widget.secondaryPane!,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WorkspaceNavRow extends StatefulWidget {
  const _WorkspaceNavRow({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.active,
    required this.compact,
    required this.onTap,
    this.badgeLabel,
  });

  final AsodyaIconData icon;
  final String label;
  final String tooltip;
  final String? badgeLabel;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_WorkspaceNavRow> createState() => _WorkspaceNavRowState();
}

class _WorkspaceNavRowState extends State<_WorkspaceNavRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    // AS3.RULE.02: left accent stripe enforces sharp 0px corners on the left edge.
    final BorderRadius radius = AsodyaRadius.forAccentEdge(
      widget.active ? AsodyaAccentEdge.left : null,
      baseRadius: AsodyaRadius.control,
    );

    final Color bgColor = widget.active
        ? tokens.brandPurple.withValues(alpha: 0.14)
        : (_hovered ? tokens.surfaceL2 : Colors.transparent);

    Widget content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 0 : AsodyaSpacing.md,
        vertical: 10,
      ),
      child: widget.compact
          ? Center(
              child: AsodyaIcon(
                widget.icon,
                size: 18,
                color: widget.active ? tokens.brandPurple : tokens.inkMuted,
              ),
            )
          : Row(
              children: <Widget>[
                AsodyaIcon(
                  widget.icon,
                  size: 18,
                  color: widget.active ? tokens.brandPurple : tokens.inkMuted,
                ),
                const SizedBox(width: AsodyaSpacing.md),
                Expanded(
                  child: AsodyaTruncatedText(
                    widget.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: widget.active || _hovered
                              ? tokens.inkPrimary
                              : tokens.inkMuted,
                          fontWeight:
                              widget.active ? FontWeight.w600 : FontWeight.w500,
                        ),
                  ),
                ),
                if (widget.badgeLabel != null &&
                    widget.badgeLabel!.isNotEmpty) ...<Widget>[
                  const SizedBox(width: AsodyaSpacing.xs),
                  AsodyaBadge(
                    label: widget.badgeLabel!,
                    tone: AsodyaBadgeTone.neutral,
                  ),
                ],
              ],
            ),
    );

    Widget tile = AnimatedContainer(
      duration: ext.motion.effectiveFast,
      curve: ext.motion.standardCurve,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: _focused
            ? Border.all(color: tokens.focusRing, width: 1.5)
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: <Widget>[
            content,
            if (widget.active)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: AsodyaRadius.accentStripeThickness,
                child: ColoredBox(color: tokens.brandPurple),
              ),
          ],
        ),
      ),
    );

    tile = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (bool value) {
        if (_hovered != value) {
          setState(() => _hovered = value);
        }
      },
      onShowFocusHighlight: (bool value) {
        if (_focused != value) {
          setState(() => _focused = value);
        }
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent _) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: tile,
      ),
    );

    if (widget.compact) {
      tile = Tooltip(message: widget.tooltip, child: tile);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AsodyaSpacing.xs),
      child: Semantics(
        button: true,
        selected: widget.active,
        label: widget.label,
        child: tile,
      ),
    );
  }
}

class _MobileBottomBarItem extends StatelessWidget {
  const _MobileBottomBarItem({
    super.key,
    required this.item,
    required this.active,
    required this.onTap,
  });

  final AsodyaWorkspaceNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (active)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: AsodyaRadius.accentStripeThickness,
                child: ColoredBox(color: tokens.brandPurple),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AsodyaIcon(
                    item.icon,
                    size: 18,
                    color: active ? tokens.brandPurple : tokens.inkMuted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: active ? tokens.inkPrimary : tokens.inkMuted,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailIconButton extends StatefulWidget {
  const _RailIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final AsodyaIconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_RailIconButton> createState() => _RailIconButtonState();
}

class _RailIconButtonState extends State<_RailIconButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (bool value) {
            if (_hovered != value) {
              setState(() => _hovered = value);
            }
          },
          onShowFocusHighlight: (bool value) {
            if (_focused != value) {
              setState(() => _focused = value);
            }
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (ActivateIntent _) {
                widget.onPressed();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: AnimatedContainer(
              duration: ext.motion.effectiveFast,
              curve: ext.motion.standardCurve,
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered ? tokens.surfaceL2 : Colors.transparent,
                borderRadius: AsodyaRadius.controlBorder,
                border: Border.all(
                  color: _focused ? tokens.focusRing : tokens.border,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: AsodyaIcon(
                widget.icon,
                size: 16,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
