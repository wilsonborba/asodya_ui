import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icon_data.dart';

/// Annotations-pattern interactive workspace item card with subtle hover surface
/// shift (`surfaceL1` -> `surfaceL2`), optional `0px`-corner accent edge,
/// leading icon container, status badge, muted preview body, metadata chips,
/// trailing quick action slot, and optional progressive-disclosure details.
///
/// Follows `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`, `UXL.03`):
/// [accentEdge] defaults to `null` and must be reserved strictly for active
/// navigation or selection, or critical warning or danger alerts. For simple
/// list items, prefer cardless [AsodyaHairlineRow] to avoid card soup.
class AsodyaWorkspaceCard extends StatefulWidget {
  const AsodyaWorkspaceCard({
    super.key,
    required this.title,
    this.subtitle,
    this.preview,
    this.icon,
    this.statusBadge,
    this.metadata = const <Widget>[],
    this.trailing,
    this.details,
    this.accentEdge,
    this.accentColor,
    this.selected = false,
    this.maxWidth = AsodyaSpacing.cardDefaultMaxWidth,
    this.onTap,
  });

  static const Key surfaceKey = ValueKey<String>('asodya_workspace_card_surface');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_workspace_card_accent');

  final String title;
  final String? subtitle;
  final String? preview;
  final AsodyaIconData? icon;
  final Widget? statusBadge;
  final List<Widget> metadata;
  final Widget? trailing;
  final Widget? details;
  /// Optional colored accent stripe edge.
  ///
  /// Defaults to `null`. Per `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`,
  /// `UXL.03`), reserve this strictly for active navigation or selection, or
  /// critical warning or danger alerts. Never apply it to decorative cards.
  final AsodyaAccentEdge? accentEdge;
  final Color? accentColor;
  final bool selected;
  final double? maxWidth;
  final VoidCallback? onTap;

  @override
  State<AsodyaWorkspaceCard> createState() => _AsodyaWorkspaceCardState();
}

class _AsodyaWorkspaceCardState extends State<AsodyaWorkspaceCard> {
  bool _hovered = false;
  bool _focused = false;

  EdgeInsets _paddingForEdge() {
    const EdgeInsets base = EdgeInsets.all(14);
    switch (widget.accentEdge) {
      case null:
        return base;
      case AsodyaAccentEdge.top:
        return base.copyWith(top: base.top + AsodyaRadius.accentStripeThickness);
      case AsodyaAccentEdge.bottom:
        return base.copyWith(
          bottom: base.bottom + AsodyaRadius.accentStripeThickness,
        );
      case AsodyaAccentEdge.left:
        return base.copyWith(
          left: base.left + AsodyaRadius.accentStripeThickness,
        );
      case AsodyaAccentEdge.right:
        return base.copyWith(
          right: base.right + AsodyaRadius.accentStripeThickness,
        );
    }
  }

  Widget _accentStripe(Color color) {
    switch (widget.accentEdge!) {
      case AsodyaAccentEdge.top:
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(
            key: AsodyaWorkspaceCard.accentStripeKey,
            color: color,
          ),
        );
      case AsodyaAccentEdge.bottom:
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(
            key: AsodyaWorkspaceCard.accentStripeKey,
            color: color,
          ),
        );
      case AsodyaAccentEdge.left:
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(
            key: AsodyaWorkspaceCard.accentStripeKey,
            color: color,
          ),
        );
      case AsodyaAccentEdge.right:
        return Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(
            key: AsodyaWorkspaceCard.accentStripeKey,
            color: color,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens colors = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final BorderRadius radius = AsodyaRadius.forAccentEdge(
      widget.accentEdge,
      baseRadius: AsodyaRadius.card,
    );
    final bool interactive = widget.onTap != null;
    final Color surfaceColor = widget.selected || (interactive && _hovered)
        ? colors.surfaceL2
        : colors.surfaceL1;
    final Color borderColor = _focused
        ? colors.focusRing
        : (widget.selected || (interactive && _hovered)
            ? colors.brandPurple.withValues(alpha: 0.6)
            : colors.border);
    final Color accentColor = widget.accentColor ?? colors.brandPurple;

    Widget content = Padding(
      padding: _paddingForEdge(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.icon != null) ...<Widget>[
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.selected
                        ? colors.brandPurple.withValues(alpha: 0.14)
                        : colors.surfaceL2,
                    borderRadius: AsodyaRadius.controlBorder,
                    border: Border.all(
                      color: widget.selected
                          ? colors.brandPurple.withValues(alpha: 0.45)
                          : colors.border,
                    ),
                  ),
                  child: AsodyaIcon(
                    widget.icon!,
                    size: 17,
                    color: widget.selected
                        ? colors.brandPurple
                        : colors.inkPrimary,
                  ),
                ),
                const SizedBox(width: AsodyaSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.inkPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.statusBadge != null) ...<Widget>[
                          const SizedBox(width: AsodyaSpacing.sm),
                          widget.statusBadge!,
                        ],
                      ],
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.inkMuted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.trailing != null) ...<Widget>[
                const SizedBox(width: AsodyaSpacing.sm),
                widget.trailing!,
              ],
            ],
          ),
          if (widget.preview != null && widget.preview!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AsodyaSpacing.sm),
            Text(
              widget.preview!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
            ),
          ],
          if (widget.metadata.isNotEmpty) ...<Widget>[
            const SizedBox(height: AsodyaSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: widget.metadata,
            ),
          ],
        ],
      ),
    );

    if (interactive) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: radius,
          onHover: (bool value) {
            if (_hovered != value) {
              setState(() => _hovered = value);
            }
          },
          onFocusChange: (bool value) {
            if (_focused != value) {
              setState(() => _focused = value);
            }
          },
          child: content,
        ),
      );
    }

    Widget card = AnimatedContainer(
      key: AsodyaWorkspaceCard.surfaceKey,
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: _focused ? 1.5 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                content,
                AnimatedSize(
                  duration: motion.effectiveFast,
                  curve: motion.standardCurve,
                  alignment: Alignment.topCenter,
                  child: widget.details != null
                      ? Container(
                          padding: const EdgeInsets.all(AsodyaSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.surfaceL2,
                            border: Border(
                              top: BorderSide(color: colors.border),
                            ),
                          ),
                          child: widget.details!,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            if (widget.accentEdge != null) _accentStripe(accentColor),
          ],
        ),
      ),
    );

    if (widget.maxWidth != null && widget.maxWidth!.isFinite) {
      card = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth!),
        child: card,
      );
    }

    return card;
  }
}
