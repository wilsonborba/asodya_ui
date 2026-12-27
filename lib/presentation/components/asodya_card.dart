import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Canonical Asodya v3 surface card enforcing fixed intrinsic proportions
/// (`AS3.RULE.01`) and strict `0px` straight corners on any colored accent
/// edge (`AS3.RULE.02`).
///
/// Follows `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`):
/// - Prefer open-canvas [AsodyaCanvasSection] or [AsodyaHairlineRow] when
///   proximity or `1px` hairlines separate content cleanly (`UXG.01`, `UXG.02`).
/// - [accentEdge] defaults to `null` and must be reserved strictly for active
///   navigation or selection, or critical warning or danger alerts (`UXL.03`).
///   Never apply colored edge stripes to decorative or static cards.
class AsodyaCard extends StatefulWidget {
  const AsodyaCard({
    super.key,
    required this.child,
    this.accentEdge,
    this.accentColor,
    this.accentThickness = AsodyaRadius.accentStripeThickness,
    this.maxWidth = AsodyaSpacing.cardDefaultMaxWidth,
    this.padding = AsodyaSpacing.cardPadding,
    this.borderRadius = AsodyaRadius.card,
    this.backgroundColor,
    this.borderColor,
    this.elevated = false,
    this.onTap,
    this.focusNode,
    this.alignment = Alignment.topLeft,
    this.semanticLabel,
  });

  static const Key surfaceKey = ValueKey<String>('asodya_card_surface');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_card_accent_stripe');

  final Widget child;
  /// Optional colored accent stripe edge.
  ///
  /// Defaults to `null`. Per `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`,
  /// `UXL.03`), reserve this strictly for active navigation, active selection,
  /// or critical warning or danger alerts. Never use it on decorative or static
  /// cards.
  final AsodyaAccentEdge? accentEdge;
  final Color? accentColor;
  final double accentThickness;

  /// Fixed intrinsic width guard (`AS3.RULE.01`). Defaults to `560.0`.
  /// Pass `null` or `double.infinity` when an enclosing grid already governs
  /// intrinsic width.
  final double? maxWidth;

  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool elevated;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final AlignmentGeometry alignment;
  final String? semanticLabel;

  @override
  State<AsodyaCard> createState() => _AsodyaCardState();
}

class _AsodyaCardState extends State<AsodyaCard> {
  bool _hovered = false;
  bool _focused = false;

  EdgeInsets _resolveContentPadding(TextDirection direction) {
    final EdgeInsets base = widget.padding.resolve(direction);
    if (widget.accentEdge == null) {
      return base;
    }
    switch (widget.accentEdge!) {
      case AsodyaAccentEdge.top:
        return base.copyWith(top: base.top + widget.accentThickness);
      case AsodyaAccentEdge.bottom:
        return base.copyWith(bottom: base.bottom + widget.accentThickness);
      case AsodyaAccentEdge.left:
        return base.copyWith(left: base.left + widget.accentThickness);
      case AsodyaAccentEdge.right:
        return base.copyWith(right: base.right + widget.accentThickness);
    }
  }

  Widget _buildAccentStripe(Color color) {
    switch (widget.accentEdge!) {
      case AsodyaAccentEdge.top:
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.accentThickness,
          child: ColoredBox(key: AsodyaCard.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.bottom:
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: widget.accentThickness,
          child: ColoredBox(key: AsodyaCard.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.left:
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaCard.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.right:
        return Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaCard.accentStripeKey, color: color),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens colors = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;
    final TextDirection direction = Directionality.of(context);

    final BorderRadius resolvedRadius = AsodyaRadius.forAccentEdge(
      widget.accentEdge,
      baseRadius: widget.borderRadius,
    );

    final bool isInteractive = widget.onTap != null;
    final Color baseSurface = widget.backgroundColor ??
        (widget.elevated ? colors.surfaceL2 : colors.surfaceL1);
    final Color effectiveSurface = isInteractive && _hovered
        ? (widget.elevated ? colors.surfaceL2Hover : colors.surfaceL2)
        : baseSurface;
    final Color effectiveBorder =
        _focused ? colors.focusRing : (widget.borderColor ?? colors.border);
    final Color resolvedAccent = widget.accentColor ?? colors.brandPurple;

    final List<BoxShadow>? shadows = !ext.isDark && widget.elevated
        ? <BoxShadow>[
            BoxShadow(
              color: AsodyaColors.obsidianBlack.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
        : null;

    Widget content = Padding(
      padding: _resolveContentPadding(direction),
      child: widget.child,
    );

    if (isInteractive) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          focusNode: widget.focusNode,
          borderRadius: resolvedRadius,
          splashColor: colors.brandPurple.withValues(alpha: 0.10),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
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

    Widget surface = AnimatedContainer(
      key: AsodyaCard.surfaceKey,
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      decoration: BoxDecoration(
        color: effectiveSurface,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: effectiveBorder,
          width: _focused ? 2 : 1,
        ),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: widget.accentEdge == null
            ? content
            : Stack(
                children: <Widget>[
                  content,
                  _buildAccentStripe(resolvedAccent),
                ],
              ),
      ),
    );

    if (widget.maxWidth != null && widget.maxWidth!.isFinite) {
      surface = Align(
        alignment: widget.alignment,
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth!),
          child: surface,
        ),
      );
    }

    if (widget.semanticLabel != null) {
      surface = Semantics(
        container: true,
        label: widget.semanticLabel,
        button: isInteractive,
        child: surface,
      );
    }

    return surface;
  }
}
