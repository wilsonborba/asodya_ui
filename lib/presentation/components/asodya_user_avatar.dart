import 'package:flutter/material.dart';

import '../../core/asodya_urls.dart';
import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../../domain/models/asodya_app_id.dart';
import '../../domain/models/asodya_shell_models.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icon_data.dart';
import '../icons/asodya_icons.dart';

enum _AvatarMenuAction {
  profile,
  support,
  admin,
  toggleTheme,
  signOut,
}

/// Shared Asodya user avatar loading the user's photo strictly from
/// `GET https://api.asodya.com/user/avatar/v1/{userUuidId}` (`ASB.2`, never
/// `/apps/profile/`) with graceful initials or workflow-icon fallback and an
/// optional account dropdown menu.
class AsodyaUserAvatar extends StatefulWidget {
  const AsodyaUserAvatar({
    super.key,
    required this.userUuidId,
    this.displayName,
    this.email,
    this.accessLevel = 0,
    this.app,
    this.size = 34.0,
    this.apiBaseUrl = AsodyaUrls.apiBaseUrl,
    this.avatarUrl,
    this.avatarUrlOverride,
    this.imageHeaders,
    this.imageProviderOverride,
    this.enableMenu = true,
    this.showAdminLink = true,
    this.onOpenUri,
    this.onProfileTap,
    this.onSupportTap,
    this.onAdminTap,
    this.onToggleTheme,
    this.onSignOut,
    this.onTap,
    this.semanticLabel,
  });

  /// Convenience constructor reading identity fields from [profile].
  ///
  /// Supply [accessLevelOverride] when a parent shell overrides the effective
  /// access level for Admin portal visibility.
  factory AsodyaUserAvatar.fromProfile(
    AsodyaUserProfile profile, {
    Key? key,
    AsodyaAppId? app,
    int? accessLevelOverride,
    double size = 34.0,
    String apiBaseUrl = AsodyaUrls.apiBaseUrl,
    String? avatarUrl,
    ImageProvider? imageProviderOverride,
    bool enableMenu = true,
    bool showAdminLink = true,
    AsodyaUriCallback? onOpenUri,
    VoidCallback? onProfileTap,
    VoidCallback? onSupportTap,
    VoidCallback? onAdminTap,
    VoidCallback? onToggleTheme,
    VoidCallback? onSignOut,
    VoidCallback? onTap,
    String? semanticLabel,
  }) {
    return AsodyaUserAvatar(
      key: key,
      userUuidId: profile.userUuidId,
      displayName: profile.displayName,
      email: profile.email,
      accessLevel: accessLevelOverride ?? profile.accessLevel,
      app: app,
      size: size,
      apiBaseUrl: apiBaseUrl,
      avatarUrl: avatarUrl ?? profile.avatarUrl,
      avatarUrlOverride: profile.avatarUrlOverride,
      imageHeaders: profile.avatarHeaders,
      imageProviderOverride: imageProviderOverride,
      enableMenu: enableMenu,
      showAdminLink: showAdminLink,
      onOpenUri: onOpenUri,
      onProfileTap: onProfileTap,
      onSupportTap: onSupportTap,
      onAdminTap: onAdminTap,
      onToggleTheme: onToggleTheme,
      onSignOut: onSignOut,
      onTap: onTap,
      semanticLabel: semanticLabel,
    );
  }

  static const Key buttonKey = ValueKey<String>('asodya_user_avatar_button');
  static const Key imageKey = ValueKey<String>('asodya_user_avatar_image');
  static const Key fallbackKey =
      ValueKey<String>('asodya_user_avatar_fallback');
  static const Key menuProfileKey =
      ValueKey<String>('asodya_user_avatar_menu_profile');
  static const Key menuSupportKey =
      ValueKey<String>('asodya_user_avatar_menu_support');
  static const Key menuAdminKey =
      ValueKey<String>('asodya_user_avatar_menu_admin');
  static const Key menuThemeKey =
      ValueKey<String>('asodya_user_avatar_menu_theme');
  static const Key menuSignOutKey =
      ValueKey<String>('asodya_user_avatar_menu_sign_out');

  /// Canonical account UUID (`user_uuid_id`, Rule 25).
  final String userUuidId;

  /// Optional display name shown in the menu header and used for initials.
  final String? displayName;

  /// Optional email address shown in the menu header and used for initials.
  final String? email;

  /// User role level. Strictly `1` reveals the Admin portal menu action.
  final int accessLevel;

  /// Originating Asodya app used to populate `?app=<slug>` on Support links.
  final AsodyaAppId? app;

  /// Diameter of the circular avatar in logical pixels.
  final double size;

  /// Public API gateway base URL. Defaults to `https://api.asodya.com`.
  final String apiBaseUrl;

  /// Optional explicit versioned avatar URL (relative or absolute). Takes
  /// precedence over [avatarUrlOverride].
  final String? avatarUrl;

  /// Optional explicit avatar URL override.
  final String? avatarUrlOverride;

  /// Optional HTTP headers forwarded when requesting the avatar stream.
  final Map<String, String>? imageHeaders;

  /// Optional [ImageProvider] override for offline caches or widget tests.
  final ImageProvider? imageProviderOverride;

  /// Enables the interactive account dropdown menu (`Profile`, `Support`,
  /// optional `Admin`, optional theme toggle, `Sign Out`).
  final bool enableMenu;

  /// Permits rendering the `Admin` shortcut when [accessLevel] equals `1`.
  final bool showAdminLink;

  /// Universal external URI launcher callback.
  final AsodyaUriCallback? onOpenUri;

  /// Custom handler for the `Profile` menu action.
  final VoidCallback? onProfileTap;

  /// Custom handler for the `Support` menu action.
  final VoidCallback? onSupportTap;

  /// Custom handler for the `Admin` menu action (`accessLevel == 1`).
  final VoidCallback? onAdminTap;

  /// Optional callback toggling Dark and Light theme mode.
  final VoidCallback? onToggleTheme;

  /// Optional callback signing out the active device session.
  final VoidCallback? onSignOut;

  /// Tap callback used when [enableMenu] is `false`.
  final VoidCallback? onTap;

  /// Accessibility label for screen readers.
  final String? semanticLabel;

  /// Resolved shared avatar endpoint URI (`GET /user/avatar/v1/{userUuidId}`),
  /// honoring versioned [avatarUrl] or [avatarUrlOverride], or `null` when both
  /// overrides and [userUuidId] are blank.
  Uri? get resolvedAvatarUri {
    final String? direct = avatarUrl?.trim();
    final String? effectiveOverride =
        (direct != null && direct.isNotEmpty) ? direct : avatarUrlOverride;
    return AsodyaUrls.resolveUserAvatarUri(
      userUuidId,
      avatarUrl: effectiveOverride,
      baseUrl: apiBaseUrl,
    );
  }

  /// True strictly when [showAdminLink] is enabled and [accessLevel] is `1`.
  bool get canShowAdmin => showAdminLink && accessLevel == 1;

  /// Fallback uppercase initials computed from [displayName] or [email].
  String get initials => computeAsodyaInitials(
        displayName: displayName,
        email: email,
      );

  @override
  State<AsodyaUserAvatar> createState() => _AsodyaUserAvatarState();
}

class _AsodyaUserAvatarState extends State<AsodyaUserAvatar> {
  bool _hovered = false;
  bool _focused = false;

  void _handleAction(_AvatarMenuAction action) {
    switch (action) {
      case _AvatarMenuAction.profile:
        if (widget.onProfileTap != null) {
          widget.onProfileTap!();
        } else {
          widget.onOpenUri?.call(AsodyaUrls.profileUri);
        }
      case _AvatarMenuAction.support:
        if (widget.onSupportTap != null) {
          widget.onSupportTap!();
        } else {
          widget.onOpenUri?.call(AsodyaUrls.supportUri(app: widget.app));
        }
      case _AvatarMenuAction.admin:
        if (widget.onAdminTap != null) {
          widget.onAdminTap!();
        } else {
          widget.onOpenUri?.call(AsodyaUrls.adminUri);
        }
      case _AvatarMenuAction.toggleTheme:
        widget.onToggleTheme?.call();
      case _AvatarMenuAction.signOut:
        widget.onSignOut?.call();
    }
  }

  Widget _buildFallback(AsodyaColorTokens tokens) {
    final String initials = widget.initials;
    final Color background = tokens.brightness == Brightness.dark
        ? tokens.obsidianSurface
        : tokens.surfaceL2;
    final Color foreground =
        initials.isNotEmpty ? tokens.brandPurple : tokens.inkMuted;

    return Container(
      key: AsodyaUserAvatar.fallbackKey,
      width: widget.size,
      height: widget.size,
      color: background,
      alignment: Alignment.center,
      child: initials.isNotEmpty
          ? Text(
              initials,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: (widget.size * 0.38).clamp(11.0, 18.0),
                fontWeight: FontWeight.w700,
                color: foreground,
                height: 1.0,
              ),
            )
          : AsodyaIcon(
              AsodyaIcons.user,
              size: (widget.size * 0.54).clamp(14.0, 24.0),
              color: foreground,
            ),
    );
  }

  Widget _buildAvatarCircle(
    AsodyaColorTokens tokens,
    AsodyaMotionTheme motion,
  ) {
    final Uri? avatarUri = widget.resolvedAvatarUri;
    final ImageProvider? provider = widget.imageProviderOverride ??
        (avatarUri == null
            ? null
            : NetworkImage(
                avatarUri.toString(),
                headers: widget.imageHeaders,
              ));

    final Widget visual = provider == null
        ? _buildFallback(tokens)
        : Image(
            key: AsodyaUserAvatar.imageKey,
            image: provider,
            width: widget.size,
            height: widget.size,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            frameBuilder: (
              BuildContext context,
              Widget child,
              int? frame,
              bool wasSynchronouslyLoaded,
            ) {
              if (wasSynchronouslyLoaded || frame != null) {
                return child;
              }
              return _buildFallback(tokens);
            },
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stackTrace,
            ) {
              return _buildFallback(tokens);
            },
          );

    final Color borderColor = _focused
        ? tokens.focusRing
        : (_hovered ? tokens.brandPurple : tokens.border);

    return AnimatedContainer(
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _focused ? tokens.focusRing : Colors.transparent,
          width: 2,
        ),
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 1.25),
        ),
        child: ClipOval(child: visual),
      ),
    );
  }

  List<PopupMenuEntry<_AvatarMenuAction>> _buildMenuEntries(
    BuildContext context,
    AsodyaThemeExtension ext,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String heading = (widget.displayName?.trim().isNotEmpty == true)
        ? widget.displayName!.trim()
        : 'Account';
    final String? subheading = (widget.email?.trim().isNotEmpty == true)
        ? widget.email!.trim()
        : null;

    final List<PopupMenuEntry<_AvatarMenuAction>> entries =
        <PopupMenuEntry<_AvatarMenuAction>>[
      PopupMenuItem<_AvatarMenuAction>(
        enabled: false,
        height: subheading == null ? 40 : 52,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                heading,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  color: tokens.inkPrimary,
                ),
              ),
              if (subheading != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subheading,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const PopupMenuDivider(height: 8),
      _menuEntry(
        key: AsodyaUserAvatar.menuProfileKey,
        value: _AvatarMenuAction.profile,
        icon: AsodyaIcons.user,
        label: 'Profile',
        tokens: tokens,
        textTheme: textTheme,
      ),
      _menuEntry(
        key: AsodyaUserAvatar.menuSupportKey,
        value: _AvatarMenuAction.support,
        icon: AsodyaIcons.support,
        label: 'Support',
        tokens: tokens,
        textTheme: textTheme,
      ),
    ];

    if (widget.canShowAdmin) {
      entries.add(
        _menuEntry(
          key: AsodyaUserAvatar.menuAdminKey,
          value: _AvatarMenuAction.admin,
          icon: AsodyaIcons.shield,
          label: 'Admin',
          tokens: tokens,
          textTheme: textTheme,
        ),
      );
    }

    if (widget.onToggleTheme != null) {
      entries.add(
        _menuEntry(
          key: AsodyaUserAvatar.menuThemeKey,
          value: _AvatarMenuAction.toggleTheme,
          icon: ext.isDark ? AsodyaIcons.sun : AsodyaIcons.moon,
          label: ext.isDark ? 'Light Mode' : 'Dark Mode',
          tokens: tokens,
          textTheme: textTheme,
        ),
      );
    }

    if (widget.onSignOut != null) {
      entries.add(const PopupMenuDivider(height: 8));
      entries.add(
        _menuEntry(
          key: AsodyaUserAvatar.menuSignOutKey,
          value: _AvatarMenuAction.signOut,
          icon: AsodyaIcons.logout,
          label: 'Sign Out',
          tokens: tokens,
          textTheme: textTheme,
          isDanger: true,
        ),
      );
    }

    return entries;
  }

  PopupMenuItem<_AvatarMenuAction> _menuEntry({
    required Key key,
    required _AvatarMenuAction value,
    required AsodyaIconData icon,
    required String label,
    required AsodyaColorTokens tokens,
    required TextTheme textTheme,
    bool isDanger = false,
  }) {
    final Color foreground =
        isDanger ? tokens.semantic.danger.accent : tokens.inkPrimary;
    return PopupMenuItem<_AvatarMenuAction>(
      key: key,
      value: value,
      height: 40,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AsodyaIcon(icon, size: 16, color: foreground),
          const SizedBox(width: AsodyaSpacing.sm),
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;
    final String effectiveLabel = widget.semanticLabel ??
        (widget.displayName?.trim().isNotEmpty == true
            ? '${widget.displayName!.trim()} account menu'
            : 'Account menu');

    final Widget circle = _buildAvatarCircle(tokens, motion);

    if (!widget.enableMenu) {
      return Semantics(
        button: widget.onTap != null,
        label: effectiveLabel,
        child: FocusableActionDetector(
          enabled: widget.onTap != null,
          mouseCursor: widget.onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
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
          child: GestureDetector(
            key: AsodyaUserAvatar.buttonKey,
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: circle,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: effectiveLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Focus(
          onFocusChange: (bool value) {
            if (_focused != value) {
              setState(() => _focused = value);
            }
          },
          child: PopupMenuButton<_AvatarMenuAction>(
            key: AsodyaUserAvatar.buttonKey,
            tooltip: effectiveLabel,
            offset: Offset(0, widget.size + 8),
            color: tokens.surfaceL1,
            surfaceTintColor: Colors.transparent,
            elevation: ext.isDark ? 0 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: AsodyaRadius.cardBorder,
              side: BorderSide(color: tokens.border),
            ),
            onSelected: _handleAction,
            itemBuilder: (BuildContext menuContext) =>
                _buildMenuEntries(menuContext, ext),
            child: circle,
          ),
        ),
      ),
    );
  }
}
