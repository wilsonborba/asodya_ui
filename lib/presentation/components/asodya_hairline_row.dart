import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Cardless hairline list row implementing `AS3.LAWS.v1` (`UXL.02`, `UXL.03`,
/// and `UXG.01`).
///
/// Uses `1px` hairline separators on the open L0 canvas instead of stacked
/// bordered cards. A crisp `3px` sharp `0px`-corner left accent stripe appears
/// strictly when [selected] is `true`.
class AsodyaHairlineRow extends StatefulWidget {
  const AsodyaHairlineRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.statusBadge,
    this.metadata = const <Widget>[],
    this.trailing,
    this.selected = false,
    this.selectedAccentColor,
    this.showBottomDivider = true,
    this.onTap,
    this.padding,
    this.minHeight = 52.0,
    this.focusNode,
  });

  static const Key surfaceKey =
      ValueKey<String>('asodya_hairline_row_surface');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_hairline_row_accent_stripe');
  static const Key bottomDividerKey =
      ValueKey<String>('asodya_hairline_row_bottom_divider');
  static const Key titleKey = ValueKey<String>('asodya_hairline_row_title');
  static const Key subtitleKey =
      ValueKey<String>('asodya_hairline_row_subtitle');

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? statusBadge;
  final List<Widget> metadata;
  final Widget? trailing;
  final bool selected;
  final Color? selectedAccentColor;
  final bool showBottomDivider;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double minHeight;
  final FocusNode? focusNode;

  @override
  State<AsodyaHairlineRow> createState() => _AsodyaHairlineRowState();
}

class _AsodyaHairlineRowState extends State<AsodyaHairlineRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final bool isInteractive = widget.onTap != null;
    final Color surfaceColor = widget.selected || (isInteractive && _hovered)
        ? tokens.surfaceL2.withValues(alpha: 0.6)
        : Colors.transparent;
    final Color stripeColor = widget.selectedAccentColor ?? tokens.brandPurple;
    final EdgeInsetsGeometry resolvedPadding = widget.padding ??
        const EdgeInsets.symmetric(
          horizontal: AsodyaSpacing.lg,
          vertical: AsodyaSpacing.md,
        );

    Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: Padding(
        padding: resolvedPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (widget.leading != null) ...<Widget>[
              widget.leading!,
              const SizedBox(width: AsodyaSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          widget.title,
                          key: AsodyaHairlineRow.titleKey,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            color: tokens.inkPrimary,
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
                    const SizedBox(height: AsodyaSpacing.xs),
                    Text(
                      widget.subtitle!,
                      key: AsodyaHairlineRow.subtitleKey,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.inkMuted,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                  if (widget.metadata.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AsodyaSpacing.xs),
                    Wrap(
                      spacing: AsodyaSpacing.sm,
                      runSpacing: AsodyaSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: widget.metadata,
                    ),
                  ],
                ],
              ),
            ),
            if (widget.trailing != null) ...<Widget>[
              const SizedBox(width: AsodyaSpacing.md),
              widget.trailing!,
            ],
          ],
        ),
      ),
    );

    if (isInteractive) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          focusNode: widget.focusNode,
          borderRadius: BorderRadius.zero,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          splashColor: tokens.brandPurple.withValues(alpha: 0.08),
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

    return Semantics(
      container: true,
      button: isInteractive,
      selected: widget.selected,
      label: widget.title,
      child: AnimatedContainer(
        key: AsodyaHairlineRow.surfaceKey,
        duration: motion.effectiveFast,
        curve: motion.standardCurve,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.zero,
          border: _focused
              ? Border.all(color: tokens.focusRing, width: 2)
              : null,
        ),
        child: Stack(
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                content,
                if (widget.showBottomDivider)
                  Container(
                    key: AsodyaHairlineRow.bottomDividerKey,
                    height: 1,
                    color: tokens.border,
                  ),
              ],
            ),
            if (widget.selected)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: AsodyaRadius.accentStripeThickness,
                child: ColoredBox(
                  key: AsodyaHairlineRow.accentStripeKey,
                  color: stripeColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
