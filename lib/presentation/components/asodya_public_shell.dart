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
import 'asodya_button.dart';
import 'asodya_footer.dart';
import 'asodya_language_selector.dart';
import 'asodya_logo.dart';
import 'asodya_shell_view_models.dart';
import 'asodya_theme_toggle.dart';
import 'asodya_user_avatar.dart';
import 'asodya_version_label.dart';

/// Canonical Asodya v3 public web shell (`AS3.NAV.VOCAB`, `R02`, `B06`, `R03`,
/// `AS3.RULE.01`, `AS3.RULE.03`, `ASB.FINAL`).
///
/// Enforces:
/// - Left brand lockup showing locked app logo + clean app name (never an
///   `Asodya ` prefix on sub-apps; tapping navigates to `/`).
/// - Left-anchored canonical tabs (`Overview`, conditional `Downloads`,
///   `About`, `Contact` -> `https://supports.asodya.com`) with sharp `0px`
///   active stripe geometry (`AS3.RULE.02`).
/// - Uncluttered right controls: Theme toggle, `Sign In` CTA or
///   [AsodyaUserAvatar], and mobile/tablet slide drawer with explicit close `X`.
/// - No-stretch bounded desktop body container (`AS3.RULE.01`) and mandatory
///   [AsodyaFooter].
class AsodyaPublicShell extends StatefulWidget {
  const AsodyaPublicShell({
    super.key,
    required this.app,
    required this.body,
    required this.version,
    required this.deployedAt,
    this.activeDestination = AsodyaPublicNavDestination.home,
    this.showOverview = true,
    this.showDownloads = false,
    this.showAbout = true,
    this.showContact = true,
    this.subTabs = const <AsodyaPublicSubTab>[],
    this.activeSubTabId,
    this.user,
    this.showThemeToggleInTopBar = true,
    this.activeLanguageCode,
    this.languageOptions = AsodyaLanguageOption.defaults,
    this.onSelectLanguage,
    this.showFooter = true,
    this.constrainBodyWidth = true,
    this.maxBodyWidth = AsodyaSpacing.contentMaxWidth,
    this.bodyPadding,
    this.scrollable = true,
    this.signInLabel = 'Sign In',
    this.apiBaseUrl = AsodyaUrls.apiBaseUrl,
    this.avatarImageProviderOverride,
    this.onNavigateRoute,
    this.onOpenUri,
    this.onLogoTap,
    this.onSignIn,
    this.onSignOut,
    this.onToggleTheme,
    this.customFooter,
    this.banner,
  });

  static const Key topBarKey = ValueKey<String>('asodya_public_shell_top_bar');
  static const Key brandButtonKey =
      ValueKey<String>('asodya_public_shell_brand_button');
  static const Key mobileMenuButtonKey =
      ValueKey<String>('asodya_public_shell_mobile_menu_button');
  static const Key mobileDrawerKey =
      ValueKey<String>('asodya_public_shell_mobile_drawer');
  static const Key mobileDrawerCloseKey =
      ValueKey<String>('asodya_public_shell_mobile_drawer_close');
  static const Key themeToggleKey =
      ValueKey<String>('asodya_public_shell_theme_toggle');
  static const Key signInButtonKey =
      ValueKey<String>('asodya_public_shell_sign_in_button');
  static const Key drawerSignInButtonKey =
      ValueKey<String>('asodya_public_shell_drawer_sign_in_button');
  static const Key drawerSignOutButtonKey =
      ValueKey<String>('asodya_public_shell_drawer_sign_out_button');
  static const Key drawerAccountHeaderKey =
      ValueKey<String>('asodya_public_shell_drawer_account_header');
  static const Key bodyContainerKey =
      ValueKey<String>('asodya_public_shell_body_container');

  static Key navItemKey(AsodyaPublicNavDestination destination) =>
      ValueKey<String>('asodya_public_shell_nav_${destination.name}');

  static Key drawerItemKey(AsodyaPublicNavDestination destination) =>
      ValueKey<String>('asodya_public_shell_drawer_${destination.name}');

  static Key subTabKey(String id) =>
      ValueKey<String>('asodya_public_shell_sub_tab_$id');

  final AsodyaAppId app;
  final Widget body;
  final String version;
  final DateTime deployedAt;
  final AsodyaPublicNavDestination activeDestination;
  final bool showOverview;
  final bool showDownloads;
  final bool showAbout;
  final bool showContact;
  final List<AsodyaPublicSubTab> subTabs;
  final String? activeSubTabId;
  final AsodyaUserProfile? user;
  final bool showThemeToggleInTopBar;
  final String? activeLanguageCode;
  final List<AsodyaLanguageOption> languageOptions;
  final ValueChanged<String>? onSelectLanguage;
  final bool showFooter;

  /// Bounds [body] inside [maxBodyWidth] so cards and forms never stretch
  /// wall-to-wall across wide desktop screens (`AS3.RULE.01`).
  final bool constrainBodyWidth;

  final double maxBodyWidth;
  final EdgeInsetsGeometry? bodyPadding;

  /// Wraps body and footer in a viewport scroll container that pins the footer
  /// cleanly at the bottom of short pages without overflowing.
  final bool scrollable;

  final String signInLabel;
  final String apiBaseUrl;
  final ImageProvider? avatarImageProviderOverride;
  final AsodyaRouteCallback? onNavigateRoute;
  final AsodyaUriCallback? onOpenUri;
  final VoidCallback? onLogoTap;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignOut;
  final VoidCallback? onToggleTheme;
  final Widget? customFooter;
  final Widget? banner;

  @override
  State<AsodyaPublicShell> createState() => _AsodyaPublicShellState();
}

class _PublicNavEntry {
  const _PublicNavEntry({
    required this.destination,
    required this.label,
    required this.icon,
    this.route,
    this.externalUri,
  });

  final AsodyaPublicNavDestination destination;
  final String label;
  final AsodyaIconData icon;
  final String? route;
  final Uri? externalUri;
}

class _AsodyaPublicShellState extends State<AsodyaPublicShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<_PublicNavEntry> _buildNavEntries() {
    final bool isMainHub = widget.app == AsodyaAppId.asodya;
    return <_PublicNavEntry>[
      if (widget.showOverview)
        const _PublicNavEntry(
          destination: AsodyaPublicNavDestination.overview,
          label: 'Overview',
          icon: AsodyaIcons.dashboard,
          route: AsodyaUrls.overviewPath,
        ),
      if (widget.showDownloads)
        const _PublicNavEntry(
          destination: AsodyaPublicNavDestination.downloads,
          label: 'Downloads',
          icon: AsodyaIcons.download,
          route: AsodyaUrls.downloadsPath,
        ),
      if (widget.showAbout)
        _PublicNavEntry(
          destination: AsodyaPublicNavDestination.about,
          label: 'About',
          icon: AsodyaIcons.info,
          route: isMainHub ? AsodyaUrls.aboutPath : null,
          externalUri: AsodyaUrls.aboutUri,
        ),
      if (widget.showContact)
        _PublicNavEntry(
          destination: AsodyaPublicNavDestination.contact,
          label: 'Contact',
          icon: AsodyaIcons.support,
          externalUri: AsodyaUrls.supportUri(app: widget.app),
        ),
    ];
  }

  void _handleBrandTap() {
    if (widget.onLogoTap != null) {
      widget.onLogoTap!();
      return;
    }
    widget.onNavigateRoute?.call(AsodyaUrls.homePath);
  }

  void _handleNavEntryTap(_PublicNavEntry entry, {bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).maybePop();
    }
    if (entry.route != null && widget.onNavigateRoute != null) {
      widget.onNavigateRoute!(entry.route!);
      return;
    }
    if (entry.externalUri != null) {
      widget.onOpenUri?.call(entry.externalUri!);
      return;
    }
    if (entry.route != null) {
      widget.onNavigateRoute?.call(entry.route!);
    }
  }

  Widget _buildTopBar(
    BuildContext context,
    AsodyaThemeExtension ext,
    bool isDesktop,
    bool isMobile,
    double viewportWidth,
    List<_PublicNavEntry> entries,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final double barHeight = isDesktop
        ? AsodyaSpacing.publicDesktopTopBarHeight
        : AsodyaSpacing.mobileHeaderHeight;
    final double horizontalPadding = viewportWidth < 360.0
        ? AsodyaSpacing.md
        : (isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl);

    return Container(
      key: AsodyaPublicShell.topBarKey,
      height: barHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxBodyWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: <Widget>[
                if (isDesktop && entries.isNotEmpty) ...<Widget>[
                  _BrandLockupButton(
                    key: AsodyaPublicShell.brandButtonKey,
                    app: widget.app,
                    onPressed: _handleBrandTap,
                  ),
                  const SizedBox(width: AsodyaSpacing.xl),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final _PublicNavEntry entry in entries)
                            _TopNavTab(
                              key: AsodyaPublicShell.navItemKey(
                                entry.destination,
                              ),
                              label: entry.label,
                              active:
                                  widget.activeDestination == entry.destination,
                              height: barHeight,
                              onPressed: () => _handleNavEntryTap(entry),
                            ),
                        ],
                      ),
                    ),
                  ),
                ] else ...<Widget>[
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _BrandLockupButton(
                        key: AsodyaPublicShell.brandButtonKey,
                        app: widget.app,
                        onPressed: _handleBrandTap,
                      ),
                    ),
                  ),
                  const SizedBox(width: AsodyaSpacing.sm),
                ],
                if (isDesktop)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (widget.activeLanguageCode != null &&
                          widget.onSelectLanguage != null) ...<Widget>[
                        AsodyaLanguageSelector(
                          activeLanguageCode: widget.activeLanguageCode!,
                          options: widget.languageOptions,
                          onSelected: widget.onSelectLanguage!,
                        ),
                        const SizedBox(width: AsodyaSpacing.sm),
                      ],
                      if (widget.showThemeToggleInTopBar &&
                          widget.onToggleTheme != null) ...<Widget>[
                        AsodyaThemeToggle(
                          key: AsodyaPublicShell.themeToggleKey,
                          onPressed: widget.onToggleTheme!,
                        ),
                        const SizedBox(width: AsodyaSpacing.sm),
                      ],
                      if (widget.user != null)
                        AsodyaUserAvatar.fromProfile(
                          widget.user!,
                          app: widget.app,
                          size: 34,
                          apiBaseUrl: widget.apiBaseUrl,
                          imageProviderOverride:
                              widget.avatarImageProviderOverride,
                          onOpenUri: widget.onOpenUri,
                          onToggleTheme: widget.onToggleTheme,
                          onSignOut: widget.onSignOut,
                        )
                      else if (widget.onSignIn != null)
                        AsodyaButton(
                          key: AsodyaPublicShell.signInButtonKey,
                          label: widget.signInLabel,
                          size: AsodyaButtonSize.small,
                          variant: AsodyaButtonVariant.primary,
                          onPressed: widget.onSignIn,
                        ),
                    ],
                  )
                else
                  _CompactIconButton(
                    key: AsodyaPublicShell.mobileMenuButtonKey,
                    icon: AsodyaIcons.menu,
                    tooltip: 'Open navigation menu',
                    size: 44.0,
                    onPressed: () =>
                        _scaffoldKey.currentState?.openEndDrawer(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubTabsBar(
    BuildContext context,
    AsodyaThemeExtension ext,
    bool isMobile,
    double viewportWidth,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final double horizontalPadding = viewportWidth < 360.0
        ? AsodyaSpacing.md
        : (isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxBodyWidth),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: <Widget>[
                for (final AsodyaPublicSubTab tab in widget.subTabs)
                  _TopNavTab(
                    key: AsodyaPublicShell.subTabKey(tab.id),
                    label: tab.label,
                    active: widget.activeSubTabId == tab.id,
                    height: 44,
                    onPressed: () => widget.onNavigateRoute?.call(tab.route),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(
    BuildContext context,
    AsodyaThemeExtension ext,
    double viewportWidth,
    List<_PublicNavEntry> entries,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasPreferences =
        (widget.activeLanguageCode != null &&
                widget.onSelectLanguage != null) ||
            widget.onToggleTheme != null;
    final bool hasAccount = widget.user != null || widget.onSignIn != null;

    return Drawer(
      key: AsodyaPublicShell.mobileDrawerKey,
      width: AsodyaSpacing.drawerWidthFor(viewportWidth),
      backgroundColor: tokens.surfaceL1,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              height: AsodyaSpacing.mobileHeaderHeight,
              padding: const EdgeInsets.symmetric(horizontal: AsodyaSpacing.lg),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AsodyaLogo(widget.app, size: 24),
                        const SizedBox(width: AsodyaSpacing.sm),
                        Flexible(
                          child: Text(
                            widget.app.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AsodyaSpacing.xs),
                  _CompactIconButton(
                    key: AsodyaPublicShell.mobileDrawerCloseKey,
                    icon: AsodyaIcons.close,
                    tooltip: 'Close navigation menu',
                    size: 44.0,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AsodyaSpacing.md),
                children: <Widget>[
                  for (final _PublicNavEntry entry in entries)
                    _DrawerNavRow(
                      key: AsodyaPublicShell.drawerItemKey(entry.destination),
                      icon: entry.icon,
                      label: entry.label,
                      active: widget.activeDestination == entry.destination,
                      onTap: () =>
                          _handleNavEntryTap(entry, closeDrawer: true),
                    ),
                  if (hasAccount) ...<Widget>[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AsodyaSpacing.sm),
                      child: Divider(),
                    ),
                    if (widget.user != null) ...<Widget>[
                      Padding(
                        key: AsodyaPublicShell.drawerAccountHeaderKey,
                        padding: const EdgeInsets.fromLTRB(
                          AsodyaSpacing.sm,
                          AsodyaSpacing.xs,
                          AsodyaSpacing.sm,
                          AsodyaSpacing.sm,
                        ),
                        child: Row(
                          children: <Widget>[
                            AsodyaUserAvatar.fromProfile(
                              widget.user!,
                              app: widget.app,
                              size: 32,
                              enableMenu: false,
                              apiBaseUrl: widget.apiBaseUrl,
                              imageProviderOverride:
                                  widget.avatarImageProviderOverride,
                            ),
                            const SizedBox(width: AsodyaSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    widget.user!.displayName ??
                                        widget.user!.email ??
                                        'Account',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: tokens.inkPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (widget.user!.email != null &&
                                      widget.user!.email!
                                          .trim()
                                          .isNotEmpty)
                                    Text(
                                      widget.user!.email!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: tokens.inkMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      _DrawerNavRow(
                        icon: AsodyaIcons.user,
                        label: 'Profile',
                        active: false,
                        onTap: () {
                          Navigator.of(context).maybePop();
                          widget.onOpenUri?.call(AsodyaUrls.profileUri);
                        },
                      ),
                      _DrawerNavRow(
                        icon: AsodyaIcons.support,
                        label: 'Support',
                        active: false,
                        onTap: () {
                          Navigator.of(context).maybePop();
                          widget.onOpenUri?.call(
                            AsodyaUrls.supportUri(app: widget.app),
                          );
                        },
                      ),
                      if (widget.user!.isAdmin)
                        _DrawerNavRow(
                          icon: AsodyaIcons.shield,
                          label: 'Admin',
                          active: false,
                          onTap: () {
                            Navigator.of(context).maybePop();
                            widget.onOpenUri?.call(AsodyaUrls.adminUri);
                          },
                        ),
                      if (widget.onSignOut != null)
                        _DrawerNavRow(
                          key: AsodyaPublicShell.drawerSignOutButtonKey,
                          icon: AsodyaIcons.logout,
                          label: 'Sign Out',
                          active: false,
                          iconColor: tokens.semantic.danger.accent,
                          textColor: tokens.semantic.danger.accent,
                          onTap: () {
                            Navigator.of(context).maybePop();
                            widget.onSignOut?.call();
                          },
                        ),
                    ] else if (widget.onSignIn != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AsodyaSpacing.xs,
                          vertical: AsodyaSpacing.xs,
                        ),
                        child: AsodyaButton(
                          key: AsodyaPublicShell.drawerSignInButtonKey,
                          label: widget.signInLabel,
                          variant: AsodyaButtonVariant.primary,
                          expand: true,
                          onPressed: () {
                            Navigator.of(context).maybePop();
                            widget.onSignIn?.call();
                          },
                        ),
                      ),
                  ],
                  if (hasPreferences) ...<Widget>[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AsodyaSpacing.sm),
                      child: Divider(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AsodyaSpacing.sm,
                        bottom: AsodyaSpacing.sm,
                      ),
                      child: Text(
                        'PREFERENCES',
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.inkMuted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    if (widget.activeLanguageCode != null &&
                        widget.onSelectLanguage != null) ...<Widget>[
                      AsodyaLanguageSelector.segmented(
                        activeLanguageCode: widget.activeLanguageCode!,
                        options: widget.languageOptions,
                        onSelected: widget.onSelectLanguage!,
                      ),
                      const SizedBox(height: AsodyaSpacing.sm),
                    ],
                    if (widget.onToggleTheme != null)
                      AsodyaThemeToggle.drawerRow(
                        onPressed: () {
                          Navigator.of(context).maybePop();
                          widget.onToggleTheme?.call();
                        },
                      ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AsodyaSpacing.lg),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tokens.border)),
              ),
              child: AsodyaVersionLabel(
                version: widget.version,
                deployedAt: widget.deployedAt,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyWidget(bool isMobile) {
    final EdgeInsetsGeometry resolvedPadding = widget.bodyPadding ??
        EdgeInsets.symmetric(
          horizontal: isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl,
          vertical: AsodyaSpacing.xl,
        );

    Widget content = Padding(
      padding: resolvedPadding,
      child: widget.body,
    );

    if (widget.constrainBodyWidth) {
      content = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          key: AsodyaPublicShell.bodyContainerKey,
          constraints: BoxConstraints(maxWidth: widget.maxBodyWidth),
          child: SizedBox(width: double.infinity, child: content),
        ),
      );
    } else {
      content = KeyedSubtree(
        key: AsodyaPublicShell.bodyContainerKey,
        child: content,
      );
    }

    return content;
  }

  Widget? _buildFooterWidget() {
    if (!widget.showFooter) {
      return null;
    }
    return widget.customFooter ??
        AsodyaFooter(
          app: widget.app,
          version: widget.version,
          deployedAt: widget.deployedAt,
          maxContentWidth: widget.maxBodyWidth,
          onNavigateRoute: widget.onNavigateRoute,
          onOpenUri: widget.onOpenUri,
        );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final List<_PublicNavEntry> entries = _buildNavEntries();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool isDesktop = AsodyaSpacing.isDesktop(width);
        final bool isMobile = AsodyaSpacing.isMobile(width);
        final Widget? footer = _buildFooterWidget();

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: ext.colors.canvas,
          endDrawer:
              isDesktop ? null : _buildDrawer(context, ext, width, entries),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _buildTopBar(context, ext, isDesktop, isMobile, width, entries),
                if (widget.subTabs.isNotEmpty)
                  _buildSubTabsBar(context, ext, isMobile, width),
                if (widget.banner != null) widget.banner!,
                Expanded(
                  child: widget.scrollable
                      ? LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints viewportConstraints,
                          ) {
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: viewportConstraints.maxHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    _buildBodyWidget(isMobile),
                                    if (footer != null) footer,
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : Column(
                          children: <Widget>[
                            Expanded(child: _buildBodyWidget(isMobile)),
                            if (footer != null) footer,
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

class _BrandLockupButton extends StatefulWidget {
  const _BrandLockupButton({
    super.key,
    required this.app,
    required this.onPressed,
  });

  final AsodyaAppId app;
  final VoidCallback onPressed;

  @override
  State<_BrandLockupButton> createState() => _BrandLockupButtonState();
}

class _BrandLockupButtonState extends State<_BrandLockupButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    return Semantics(
      button: true,
      label: '${widget.app.displayName} home',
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
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: const EdgeInsets.symmetric(
              horizontal: AsodyaSpacing.xs,
              vertical: AsodyaSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: _hovered ? tokens.surfaceL2 : Colors.transparent,
              borderRadius: AsodyaRadius.controlBorder,
              border: Border.all(
                color: _focused ? tokens.focusRing : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AsodyaLogo(widget.app, size: 28),
                const SizedBox(width: AsodyaSpacing.sm),
                Flexible(
                  child: Text(
                    widget.app.displayName,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: tokens.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNavTab extends StatefulWidget {
  const _TopNavTab({
    super.key,
    required this.label,
    required this.active,
    required this.height,
    required this.onPressed,
  });

  final String label;
  final bool active;
  final double height;
  final VoidCallback onPressed;

  @override
  State<_TopNavTab> createState() => _TopNavTabState();
}

class _TopNavTabState extends State<_TopNavTab> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    // AS3.RULE.02 + N06: strict 0px sharp corners on the bottom accent edge.
    final BorderRadius radius = AsodyaRadius.forAccentEdge(
      widget.active ? AsodyaAccentEdge.bottom : null,
      baseRadius: AsodyaRadius.control,
    );

    return Semantics(
      button: true,
      selected: widget.active,
      label: widget.label,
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
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: AsodyaSpacing.md),
            decoration: BoxDecoration(
              color: _hovered
                  ? tokens.surfaceL2
                  : (widget.active
                      ? tokens.brandPurple.withValues(alpha: 0.08)
                      : Colors.transparent),
              borderRadius: radius,
              border: _focused
                  ? Border.all(color: tokens.focusRing, width: 1.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: widget.active || _hovered
                            ? tokens.inkPrimary
                            : tokens.inkMuted,
                        fontWeight:
                            widget.active ? FontWeight.w600 : FontWeight.w500,
                      ),
                ),
                if (widget.active)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: AsodyaRadius.accentStripeThickness,
                    child: ColoredBox(color: tokens.brandPurple),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactIconButton extends StatefulWidget {
  const _CompactIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 36.0,
  });

  final AsodyaIconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  State<_CompactIconButton> createState() => _CompactIconButtonState();
}

class _CompactIconButtonState extends State<_CompactIconButton> {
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
              width: widget.size,
              height: widget.size,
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
                size: 18,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerNavRow extends StatelessWidget {
  const _DrawerNavRow({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  final AsodyaIconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final BorderRadius radius = AsodyaRadius.forAccentEdge(
      active ? AsodyaAccentEdge.left : null,
      baseRadius: AsodyaRadius.control,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AsodyaSpacing.xs),
      child: Material(
        color: active
            ? tokens.brandPurple.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AsodyaSpacing.md,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    AsodyaIcon(
                      icon,
                      size: 18,
                      color: iconColor ??
                          (active ? tokens.brandPurple : tokens.inkMuted),
                    ),
                    const SizedBox(width: AsodyaSpacing.md),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: textColor ?? tokens.inkPrimary,
                              fontWeight:
                                  active ? FontWeight.w600 : FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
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
      ),
    );
  }
}
