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
import 'asodya_footer.dart';
import 'asodya_language_selector.dart';
import 'asodya_logo.dart';
import 'asodya_theme_toggle.dart';
import 'asodya_version_label.dart';

/// Canonical calm auth-first sign-in gate for `profile.asodya.com`,
/// `supports.asodya.com`, and `admin.asodya.com` (`AS3.AUTH.GATE.01`).
///
/// Enforces:
/// - NEVER auto-redirects to SSO on page load; waits on a calm open-canvas gate
///   until the user taps Sign In.
/// - Clean minimal header with separated [AsodyaLanguageSelector] and
///   [AsodyaThemeToggle] on desktop, or mobile slide drawer `PREFERENCES`.
/// - Open L0 canvas split (`maxWidth: 960px`, zero outer card box, zero
///   decorative colored stripes) with optional borderless [visual].
/// - Built-in `accessDenied` state for non-admin sessions on `admin.asodya.com`.
class AsodyaPortalAuthGate extends StatefulWidget {
  const AsodyaPortalAuthGate({
    super.key,
    required this.app,
    required this.headline,
    required this.description,
    required this.version,
    required this.deployedAt,
    required this.onSignIn,
    this.signInLabel = 'Sign In',
    this.checkingLabel = 'Checking session...',
    this.secondaryLabel = 'Back to asodya.com',
    this.onSecondaryAction,
    this.contextNotice,
    this.errorMessage,
    this.isCheckingSession = false,
    this.accessDenied = false,
    this.accessDeniedBadgeLabel = 'Administrator access required',
    this.accessDeniedTitle = 'Restricted portal',
    this.accessDeniedDescription =
        'Your signed-in account does not have administrator permissions for this portal.',
    this.onSignOut,
    this.visual,
    this.activeLanguageCode,
    this.languageOptions = AsodyaLanguageOption.defaults,
    this.onSelectLanguage,
    this.onToggleTheme,
    this.onOpenUri,
    this.onNavigateRoute,
    this.maxContentWidth = 960.0,
  });

  static const Key topBarKey = ValueKey<String>('asodya_portal_gate_top_bar');
  static const Key mobileMenuButtonKey =
      ValueKey<String>('asodya_portal_gate_mobile_menu_button');
  static const Key mobileDrawerKey =
      ValueKey<String>('asodya_portal_gate_mobile_drawer');
  static const Key mobileDrawerCloseKey =
      ValueKey<String>('asodya_portal_gate_mobile_drawer_close');
  static const Key signInButtonKey =
      ValueKey<String>('asodya_portal_gate_sign_in_button');
  static const Key drawerSignInButtonKey =
      ValueKey<String>('asodya_portal_gate_drawer_sign_in_button');
  static const Key secondaryButtonKey =
      ValueKey<String>('asodya_portal_gate_secondary_button');
  static const Key drawerSecondaryButtonKey =
      ValueKey<String>('asodya_portal_gate_drawer_secondary_button');
  static const Key signOutButtonKey =
      ValueKey<String>('asodya_portal_gate_sign_out_button');
  static const Key drawerSignOutButtonKey =
      ValueKey<String>('asodya_portal_gate_drawer_sign_out_button');
  static const Key errorBannerKey =
      ValueKey<String>('asodya_portal_gate_error_banner');
  static const Key contextNoticeKey =
      ValueKey<String>('asodya_portal_gate_context_notice');
  static const Key accessDeniedKey =
      ValueKey<String>('asodya_portal_gate_access_denied');
  static const Key visualSlotKey =
      ValueKey<String>('asodya_portal_gate_visual_slot');

  final AsodyaAppId app;
  final String headline;
  final String description;
  final String version;
  final DateTime deployedAt;
  final VoidCallback onSignIn;
  final String signInLabel;
  final String checkingLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;
  final String? contextNotice;
  final String? errorMessage;
  final bool isCheckingSession;
  final bool accessDenied;
  final String accessDeniedBadgeLabel;
  final String accessDeniedTitle;
  final String accessDeniedDescription;
  final VoidCallback? onSignOut;
  final Widget? visual;
  final String? activeLanguageCode;
  final List<AsodyaLanguageOption> languageOptions;
  final ValueChanged<String>? onSelectLanguage;
  final VoidCallback? onToggleTheme;
  final AsodyaUriCallback? onOpenUri;
  final AsodyaRouteCallback? onNavigateRoute;
  final double maxContentWidth;

  @override
  State<AsodyaPortalAuthGate> createState() => _AsodyaPortalAuthGateState();
}

class _AsodyaPortalAuthGateState extends State<AsodyaPortalAuthGate> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _hasLanguageControl =>
      widget.activeLanguageCode != null && widget.onSelectLanguage != null;

  bool get _hasPreferences =>
      _hasLanguageControl || widget.onToggleTheme != null;

  VoidCallback? get _resolvedSecondaryAction {
    if (widget.onSecondaryAction != null) {
      return widget.onSecondaryAction;
    }
    if (widget.onOpenUri != null) {
      return () => widget.onOpenUri!(AsodyaUrls.mainUri);
    }
    return null;
  }

  Widget _buildTopBar(
    BuildContext context,
    AsodyaThemeExtension ext,
    bool isDesktop,
    bool isMobile,
    double width,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final double barHeight = isDesktop
        ? AsodyaSpacing.publicDesktopTopBarHeight
        : AsodyaSpacing.mobileHeaderHeight;
    final double horizontalPadding = width < 360.0
        ? AsodyaSpacing.md
        : (isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl);

    return Container(
      key: AsodyaPortalAuthGate.topBarKey,
      height: barHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: <Widget>[
                Expanded(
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
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: tokens.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDesktop) ...<Widget>[
                  if (_hasLanguageControl) ...<Widget>[
                    AsodyaLanguageSelector(
                      activeLanguageCode: widget.activeLanguageCode!,
                      options: widget.languageOptions,
                      onSelected: widget.onSelectLanguage!,
                    ),
                    if (widget.onToggleTheme != null)
                      const SizedBox(width: AsodyaSpacing.sm),
                  ],
                  if (widget.onToggleTheme != null)
                    AsodyaThemeToggle(onPressed: widget.onToggleTheme!),
                ] else ...<Widget>[
                  _PortalDrawerIconButton(
                    key: AsodyaPortalAuthGate.mobileMenuButtonKey,
                    icon: AsodyaIcons.menu,
                    tooltip: 'Open menu',
                    onPressed: () =>
                        _scaffoldKey.currentState?.openEndDrawer(),
                  ),
                ],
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
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final VoidCallback? secondaryAction = _resolvedSecondaryAction;

    return Drawer(
      key: AsodyaPortalAuthGate.mobileDrawerKey,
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AsodyaSpacing.xs),
                  _PortalDrawerIconButton(
                    key: AsodyaPortalAuthGate.mobileDrawerCloseKey,
                    icon: AsodyaIcons.close,
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AsodyaSpacing.lg),
                children: <Widget>[
                  if (widget.accessDenied && widget.onSignOut != null) ...<Widget>[
                    AsodyaButton(
                      key: AsodyaPortalAuthGate.drawerSignOutButtonKey,
                      label: 'Sign Out',
                      size: AsodyaButtonSize.medium,
                      variant: AsodyaButtonVariant.secondary,
                      leading: const AsodyaIcon(AsodyaIcons.logout, size: 16),
                      expand: true,
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        widget.onSignOut!();
                      },
                    ),
                  ] else if (!widget.accessDenied) ...<Widget>[
                    AsodyaButton(
                      key: AsodyaPortalAuthGate.drawerSignInButtonKey,
                      label: widget.isCheckingSession
                          ? widget.checkingLabel
                          : widget.signInLabel,
                      loading: widget.isCheckingSession,
                      size: AsodyaButtonSize.medium,
                      variant: AsodyaButtonVariant.primary,
                      leading: widget.isCheckingSession
                          ? null
                          : const AsodyaIcon(AsodyaIcons.login, size: 16),
                      expand: true,
                      onPressed: widget.isCheckingSession
                          ? null
                          : () {
                              Navigator.of(context).maybePop();
                              widget.onSignIn();
                            },
                    ),
                  ],
                  if (widget.secondaryLabel != null &&
                      secondaryAction != null) ...<Widget>[
                    const SizedBox(height: AsodyaSpacing.sm),
                    AsodyaButton(
                      key: AsodyaPortalAuthGate.drawerSecondaryButtonKey,
                      label: widget.secondaryLabel!,
                      size: AsodyaButtonSize.medium,
                      variant: AsodyaButtonVariant.ghost,
                      expand: true,
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        secondaryAction();
                      },
                    ),
                  ],
                  if (_hasPreferences) ...<Widget>[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AsodyaSpacing.md),
                      child: Divider(),
                    ),
                    Text(
                      'PREFERENCES',
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.inkMuted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: AsodyaSpacing.md),
                    if (_hasLanguageControl) ...<Widget>[
                      AsodyaLanguageSelector.segmented(
                        activeLanguageCode: widget.activeLanguageCode!,
                        options: widget.languageOptions,
                        onSelected: widget.onSelectLanguage!,
                      ),
                      const SizedBox(height: AsodyaSpacing.md),
                    ],
                    if (widget.onToggleTheme != null)
                      AsodyaThemeToggle.drawerRow(
                        onPressed: () {
                          Navigator.of(context).maybePop();
                          widget.onToggleTheme!();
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

  Widget _buildGateContent(
    BuildContext context,
    AsodyaColorTokens tokens,
    TextTheme textTheme,
    bool isWide,
    bool isMobile,
  ) {
    if (widget.accessDenied) {
      return Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          key: AsodyaPortalAuthGate.accessDeniedKey,
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AsodyaBadge(
                label: widget.accessDeniedBadgeLabel,
                tone: AsodyaBadgeTone.danger,
                accentEdge: AsodyaAccentEdge.left,
              ),
              const SizedBox(height: AsodyaSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  widget.accessDeniedTitle,
                  style: (isMobile
                          ? textTheme.headlineMedium
                          : textTheme.displaySmall)
                      ?.copyWith(
                    color: tokens.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AsodyaSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  widget.accessDeniedDescription,
                  style: textTheme.bodyLarge?.copyWith(
                    color: tokens.inkMuted,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: AsodyaSpacing.xl),
              Wrap(
                spacing: AsodyaSpacing.md,
                runSpacing: AsodyaSpacing.sm,
                children: <Widget>[
                  if (widget.onSignOut != null)
                    AsodyaButton(
                      key: AsodyaPortalAuthGate.signOutButtonKey,
                      label: 'Sign Out',
                      size: AsodyaButtonSize.large,
                      variant: AsodyaButtonVariant.secondary,
                      leading: const AsodyaIcon(AsodyaIcons.logout, size: 16),
                      onPressed: widget.onSignOut,
                    ),
                  if (widget.secondaryLabel != null &&
                      _resolvedSecondaryAction != null)
                    AsodyaButton(
                      key: AsodyaPortalAuthGate.secondaryButtonKey,
                      label: widget.secondaryLabel!,
                      size: AsodyaButtonSize.large,
                      variant: AsodyaButtonVariant.ghost,
                      onPressed: _resolvedSecondaryAction,
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final Widget copyColumn = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.visual != null ? 460 : 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.contextNotice != null &&
              widget.contextNotice!.trim().isNotEmpty) ...<Widget>[
            AsodyaBadge(
              key: AsodyaPortalAuthGate.contextNoticeKey,
              label: widget.contextNotice!.trim(),
              tone: AsodyaBadgeTone.info,
            ),
            const SizedBox(height: AsodyaSpacing.md),
          ],
          Semantics(
            header: true,
            child: Text(
              widget.headline,
              style: (isMobile
                      ? textTheme.headlineMedium
                      : textTheme.displaySmall)
                  ?.copyWith(
                color: tokens.inkPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AsodyaSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              widget.description,
              style: textTheme.bodyLarge?.copyWith(
                color: tokens.inkMuted,
                height: 1.5,
              ),
            ),
          ),
          if (widget.errorMessage != null &&
              widget.errorMessage!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AsodyaSpacing.lg),
            AsodyaBadge(
              key: AsodyaPortalAuthGate.errorBannerKey,
              label: widget.errorMessage!.trim(),
              tone: AsodyaBadgeTone.danger,
              accentEdge: AsodyaAccentEdge.left,
            ),
          ],
          const SizedBox(height: AsodyaSpacing.xl),
          Wrap(
            spacing: AsodyaSpacing.md,
            runSpacing: AsodyaSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              AsodyaButton(
                key: AsodyaPortalAuthGate.signInButtonKey,
                label: widget.isCheckingSession
                    ? widget.checkingLabel
                    : widget.signInLabel,
                loading: widget.isCheckingSession,
                size: AsodyaButtonSize.large,
                variant: AsodyaButtonVariant.primary,
                leading: widget.isCheckingSession
                    ? null
                    : const AsodyaIcon(AsodyaIcons.login, size: 18),
                onPressed: widget.isCheckingSession ? null : widget.onSignIn,
              ),
              if (widget.secondaryLabel != null &&
                  _resolvedSecondaryAction != null)
                AsodyaButton(
                  key: AsodyaPortalAuthGate.secondaryButtonKey,
                  label: widget.secondaryLabel!,
                  size: AsodyaButtonSize.large,
                  variant: AsodyaButtonVariant.ghost,
                  onPressed: _resolvedSecondaryAction,
                ),
            ],
          ),
        ],
      ),
    );

    if (widget.visual == null) {
      return Align(alignment: Alignment.centerLeft, child: copyColumn);
    }

    final Widget visualWidget = ConstrainedBox(
      key: AsodyaPortalAuthGate.visualSlotKey,
      constraints: BoxConstraints(
        maxWidth: isWide ? 400 : 320,
        maxHeight: isWide ? 360 : 260,
      ),
      child: widget.visual,
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(flex: 6, child: copyColumn),
          const SizedBox(width: AsodyaSpacing.xxxl),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: visualWidget,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        copyColumn,
        const SizedBox(height: AsodyaSpacing.xxl),
        Center(child: visualWidget),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool isDesktop = AsodyaSpacing.isDesktop(width);
        final bool isWide = width >= 840.0;
        final bool isMobile = AsodyaSpacing.isMobile(width);
        final double horizontalPadding = width < 360.0
            ? AsodyaSpacing.md
            : (isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl);

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: tokens.canvas,
          endDrawer: !isDesktop ? _buildDrawer(context, ext, width) : null,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _buildTopBar(context, ext, isDesktop, isMobile, width),
                Expanded(
                  child: LayoutBuilder(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: widget.maxContentWidth,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: horizontalPadding,
                                      vertical: isMobile
                                          ? AsodyaSpacing.xl
                                          : AsodyaSpacing.xxxl,
                                    ),
                                    child: _buildGateContent(
                                      context,
                                      tokens,
                                      textTheme,
                                      isWide,
                                      isMobile,
                                    ),
                                  ),
                                ),
                              ),
                              AsodyaFooter(
                                app: widget.app,
                                version: widget.version,
                                deployedAt: widget.deployedAt,
                                showSupport: widget.app != AsodyaAppId.supports,
                                maxContentWidth: widget.maxContentWidth,
                                onOpenUri: widget.onOpenUri,
                                onNavigateRoute: widget.onNavigateRoute,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

class _PortalDrawerIconButton extends StatelessWidget {
  const _PortalDrawerIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final AsodyaIconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens tokens = AsodyaThemeExtension.of(context).colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AsodyaRadius.controlBorder,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.surfaceL1,
              borderRadius: AsodyaRadius.controlBorder,
              border: Border.all(color: tokens.border),
            ),
            child: AsodyaIcon(icon, size: 18, color: tokens.inkPrimary),
          ),
        ),
      ),
    );
  }
}
