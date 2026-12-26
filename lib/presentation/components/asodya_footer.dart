import 'package:flutter/material.dart';

import '../../core/asodya_urls.dart';
import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../../domain/models/asodya_app_id.dart';
import '../../domain/models/asodya_shell_models.dart';
import 'asodya_logo.dart';
import 'asodya_version_label.dart';

/// Canonical Asodya v3 public footer displaying the locked app logo and clean
/// name, centralized Asodya links (`Privacy`, `Terms`, `Consent`, `Status`,
/// `Support`, `About`), and the single-line Rule 29 [AsodyaVersionLabel].
class AsodyaFooter extends StatelessWidget {
  const AsodyaFooter({
    super.key,
    required this.app,
    required this.version,
    required this.deployedAt,
    this.copyrightYear = 2026,
    this.showStatus = true,
    this.showSupport = true,
    this.showAbout = true,
    this.extraLinks = const <AsodyaFooterLink>[],
    this.onNavigateRoute,
    this.onOpenUri,
    this.maxContentWidth = AsodyaSpacing.contentMaxWidth,
  });

  static const Key footerKey = ValueKey<String>('asodya_footer');
  static const Key versionLabelKey =
      ValueKey<String>('asodya_footer_version_label');

  static Key linkKey(String id) => ValueKey<String>('asodya_footer_link_$id');

  /// Active Asodya application or portal.
  final AsodyaAppId app;

  /// Machine-readable release version string passed to [AsodyaVersionLabel].
  final String version;

  /// Machine-readable deployment instant passed to [AsodyaVersionLabel].
  final DateTime deployedAt;

  /// Copyright year displayed beside `Asodya`.
  final int copyrightYear;

  /// Shows the central `Status` (`https://asodya.com/status`) link.
  final bool showStatus;

  /// Shows the central `Support` (`https://supports.asodya.com`) link.
  final bool showSupport;

  /// Shows the central `About` (`https://asodya.com/about`) link.
  final bool showAbout;

  /// Optional app-specific footer links appended after canonical links.
  final List<AsodyaFooterLink> extraLinks;

  /// Optional in-app route callback used for local routes on `asodya.com`.
  final AsodyaRouteCallback? onNavigateRoute;

  /// External URI callback used for central `asodya.com` and `supports.asodya.com` links.
  final AsodyaUriCallback? onOpenUri;

  /// Bounded desktop container width (`AS3.RULE.01`). Defaults to `1200.0`.
  final double maxContentWidth;

  /// Resolved canonical footer links for [app].
  List<AsodyaFooterLink> get resolvedLinks {
    final bool isMainHub = app == AsodyaAppId.asodya;
    return <AsodyaFooterLink>[
      AsodyaFooterLink(
        id: 'privacy',
        label: 'Privacy',
        uri: AsodyaUrls.privacyPolicyUri,
        route: isMainHub ? AsodyaUrls.privacyPolicyPath : null,
      ),
      AsodyaFooterLink(
        id: 'terms',
        label: 'Terms',
        uri: AsodyaUrls.termsOfServiceUri,
        route: isMainHub ? AsodyaUrls.termsOfServicePath : null,
      ),
      AsodyaFooterLink(
        id: 'consent',
        label: 'Consent',
        uri: AsodyaUrls.consentUri,
        route: isMainHub ? AsodyaUrls.consentPath : null,
      ),
      if (showStatus)
        AsodyaFooterLink(
          id: 'status',
          label: 'Status',
          uri: AsodyaUrls.statusUri,
          route: isMainHub ? AsodyaUrls.statusPath : null,
        ),
      if (showSupport)
        AsodyaFooterLink(
          id: 'support',
          label: 'Support',
          uri: AsodyaUrls.supportUri(
            app: isMainHub ? null : app,
          ),
        ),
      if (showAbout)
        AsodyaFooterLink(
          id: 'about',
          label: 'About',
          uri: AsodyaUrls.aboutUri,
          route: isMainHub ? AsodyaUrls.aboutPath : null,
        ),
      ...extraLinks,
    ];
  }

  void _handleLinkTap(AsodyaFooterLink link) {
    if (link.route != null && onNavigateRoute != null) {
      onNavigateRoute!(link.route!);
      return;
    }
    if (link.uri != null && onOpenUri != null) {
      onOpenUri!(link.uri!);
      return;
    }
    if (link.route != null) {
      onOpenUri?.call(Uri.parse('${AsodyaUrls.mainBaseUrl}${link.route}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<AsodyaFooterLink> links = resolvedLinks;

    return Container(
      key: footerKey,
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.surfaceL1,
        border: Border(
          top: BorderSide(color: tokens.border),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isMobile = AsodyaSpacing.isMobile(
                constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : MediaQuery.sizeOf(context).width,
              );

              final Widget brandMeta = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AsodyaLogo(app, size: 24),
                      const SizedBox(width: AsodyaSpacing.sm),
                      Text(
                        app.displayName,
                        maxLines: 1,
                        softWrap: false,
                        style: textTheme.titleMedium?.copyWith(
                          color: tokens.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AsodyaSpacing.sm),
                  Text(
                    'Copyright $copyrightYear Asodya',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AsodyaSpacing.xs),
                  AsodyaVersionLabel(
                    key: versionLabelKey,
                    version: version,
                    deployedAt: deployedAt,
                  ),
                ],
              );

              final Widget linksWrap = Wrap(
                spacing: AsodyaSpacing.xs,
                runSpacing: AsodyaSpacing.xs,
                alignment:
                    isMobile ? WrapAlignment.start : WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final AsodyaFooterLink link in links)
                    _AsodyaFooterLinkButton(
                      key: linkKey(link.id),
                      label: link.label,
                      onPressed: () => _handleLinkTap(link),
                    ),
                ],
              );

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? AsodyaSpacing.lg : AsodyaSpacing.xl,
                  vertical: AsodyaSpacing.xl,
                ),
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          brandMeta,
                          const SizedBox(height: AsodyaSpacing.lg),
                          linksWrap,
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Flexible(flex: 2, child: brandMeta),
                          const SizedBox(width: AsodyaSpacing.xl),
                          Flexible(flex: 3, child: linksWrap),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AsodyaFooterLinkButton extends StatefulWidget {
  const _AsodyaFooterLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  State<_AsodyaFooterLinkButton> createState() =>
      _AsodyaFooterLinkButtonState();
}

class _AsodyaFooterLinkButtonState extends State<_AsodyaFooterLinkButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;

    return FocusableActionDetector(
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
          padding: const EdgeInsets.symmetric(
            horizontal: AsodyaSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: _hovered ? tokens.surfaceL2 : Colors.transparent,
            borderRadius: AsodyaRadius.controlBorder,
            border: Border.all(
              color: _focused ? tokens.focusRing : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            softWrap: false,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _hovered ? tokens.inkPrimary : tokens.inkMuted,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}
