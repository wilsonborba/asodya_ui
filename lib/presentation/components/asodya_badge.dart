import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Alias for semantic badge tones (`info`, `success`, `caution`, `warning`,
/// `danger`, `neutral`).
typedef AsodyaBadgeTone = AsodyaSemanticTone;

/// Semantic status badge with soft pastel rest fills that transition to
/// saturated hover fills while preserving WCAG AAA ink contrast on Dark and
/// Light themes.
///
/// Supports optional [accentEdge] with strict `0px` straight corners per
/// `AS3.RULE.02`.
class AsodyaBadge extends StatefulWidget {
  const AsodyaBadge({
    super.key,
    required this.label,
    this.tone = AsodyaBadgeTone.neutral,
    this.accentEdge,
    this.accentThickness = AsodyaRadius.badgeAccentStripeThickness,
    this.leading,
    this.showDot = false,
    this.uppercase = false,
    this.onTap,
    this.padding = AsodyaSpacing.badgePadding,
    this.semanticLabel,
  });

  static const Key containerKey = ValueKey<String>('asodya_badge_container');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_badge_accent_stripe');

  final String label;
  final AsodyaBadgeTone tone;
  final AsodyaAccentEdge? accentEdge;
  final double accentThickness;
  final Widget? leading;
  final bool showDot;
  final bool uppercase;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  State<AsodyaBadge> createState() => _AsodyaBadgeState();
}

class _AsodyaBadgeState extends State<AsodyaBadge> {
  bool _hovered = false;
  bool _focused = false;

  EdgeInsets _resolvePadding(TextDirection direction) {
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
          child: ColoredBox(key: AsodyaBadge.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.bottom:
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: widget.accentThickness,
          child: ColoredBox(key: AsodyaBadge.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.left:
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaBadge.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.right:
        return Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaBadge.accentStripeKey, color: color),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaMotionTheme motion = ext.motion;
    final AsodyaSemanticColorSet colorSet =
        ext.colors.semantic.forTone(widget.tone);
    final TextDirection direction = Directionality.of(context);

    final bool active = _hovered || _focused;
    final Color fill = active ? colorSet.hoverFill : colorSet.restFill;
    final Color ink = active ? colorSet.hoverInk : colorSet.restInk;
    final Color borderColor = _focused
        ? ext.colors.focusRing
        : (active ? colorSet.accent : colorSet.border);

    final BorderRadius resolvedRadius = AsodyaRadius.forAccentEdge(
      widget.accentEdge,
      baseRadius: AsodyaRadius.tag,
    );

    final String displayLabel =
        widget.uppercase ? widget.label.toUpperCase() : widget.label;

    final TextStyle labelStyle =
        (Theme.of(context).textTheme.labelMedium ?? const TextStyle()).copyWith(
      color: ink,
      fontWeight: FontWeight.w600,
      fontSize: 12,
      height: 1.2,
    );

    Widget inner = Padding(
      padding: _resolvePadding(direction),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.leading != null) ...<Widget>[
            IconTheme(
              data: IconThemeData(size: 13, color: ink),
              child: widget.leading!,
            ),
            const SizedBox(width: 5),
          ] else if (widget.showDot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? ink : colorSet.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              displayLabel,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
          ),
        ],
      ),
    );

    Widget badge = AnimatedContainer(
      key: AsodyaBadge.containerKey,
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: borderColor,
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: widget.accentEdge == null
            ? inner
            : Stack(
                children: <Widget>[
                  inner,
                  _buildAccentStripe(colorSet.accent),
                ],
              ),
      ),
    );

    if (widget.onTap != null) {
      badge = FocusableActionDetector(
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
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: badge,
        ),
      );
    } else {
      badge = MouseRegion(
        onEnter: (_) {
          if (!_hovered) {
            setState(() => _hovered = true);
          }
        },
        onExit: (_) {
          if (_hovered) {
            setState(() => _hovered = false);
          }
        },
        child: badge,
      );
    }

    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      button: widget.onTap != null,
      child: badge,
    );
  }
}
