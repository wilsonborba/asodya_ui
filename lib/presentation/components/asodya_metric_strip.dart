import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icon_data.dart';

/// Compact, bounded KPI metric tile derived from the Annotations dashboard
/// stats strip (`AS3.RULE.01` width guard and `AS3.RULE.02` 0px accent corner).
///
/// Follows `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`, `UXL.03`):
/// [accentEdge] defaults to `null` and must be reserved strictly for active
/// selection or critical warning or danger alerts, never decorative KPI tiles.
class AsodyaMetricTile extends StatefulWidget {
  const AsodyaMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.icon,
    this.accentEdge,
    this.accentColor,
    this.maxWidth = AsodyaSpacing.cardDefaultMaxWidth,
    this.onTap,
  });

  static const Key surfaceKey = ValueKey<String>('asodya_metric_tile_surface');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_metric_tile_accent');

  final String label;
  final String value;
  final String? hint;
  final AsodyaIconData? icon;
  /// Optional colored accent stripe edge.
  ///
  /// Defaults to `null`. Per `AS3.LAWS.v1` (`9a9a1a81e255429dbc57e910fdeb4ccf`,
  /// `UXL.03`), reserve this strictly for active selection or critical warning
  /// or danger alerts. Never apply colored stripes to decorative KPI tiles.
  final AsodyaAccentEdge? accentEdge;
  final Color? accentColor;
  final double? maxWidth;
  final VoidCallback? onTap;

  @override
  State<AsodyaMetricTile> createState() => _AsodyaMetricTileState();
}

class _AsodyaMetricTileState extends State<AsodyaMetricTile> {
  bool _hovered = false;
  bool _focused = false;

  EdgeInsets _paddingForEdge() {
    const EdgeInsets base = EdgeInsets.symmetric(
      horizontal: AsodyaSpacing.lg,
      vertical: 14,
    );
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
          child: ColoredBox(key: AsodyaMetricTile.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.bottom:
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(key: AsodyaMetricTile.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.left:
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(key: AsodyaMetricTile.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.right:
        return Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: AsodyaRadius.accentStripeThickness,
          child: ColoredBox(key: AsodyaMetricTile.accentStripeKey, color: color),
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
    final Color surfaceColor =
        interactive && _hovered ? colors.surfaceL2 : colors.surfaceL1;
    final Color borderColor =
        _focused ? colors.focusRing : colors.border;
    final Color accentColor = widget.accentColor ?? colors.brandPurple;

    Widget body = Padding(
      padding: _paddingForEdge(),
      child: Row(
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceL2,
                borderRadius: AsodyaRadius.controlBorder,
                border: Border.all(color: colors.border),
              ),
              child: AsodyaIcon(
                widget.icon!,
                size: 18,
                color: colors.inkPrimary,
              ),
            ),
            const SizedBox(width: AsodyaSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: colors.inkMuted),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      widget.value,
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.inkPrimary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    if (widget.hint != null && widget.hint!.isNotEmpty) ...<Widget>[
                      const SizedBox(width: AsodyaSpacing.sm),
                      Expanded(
                        child: Text(
                          widget.hint!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.inkMuted,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (interactive) {
      body = Material(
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
          child: body,
        ),
      );
    }

    Widget tile = AnimatedContainer(
      key: AsodyaMetricTile.surfaceKey,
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
            body,
            if (widget.accentEdge != null) _accentStripe(accentColor),
          ],
        ),
      ),
    );

    if (widget.maxWidth != null && widget.maxWidth!.isFinite) {
      tile = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth!),
        child: tile,
      );
    }

    return tile;
  }
}

/// Responsive horizontal strip laying out [AsodyaMetricTile] cards cleanly from
/// `320px` phones through `1440px` desktop dashboards.
class AsodyaMetricStrip extends StatelessWidget {
  const AsodyaMetricStrip({
    super.key,
    required this.tiles,
    this.spacing = AsodyaSpacing.md,
    this.compactBreakpoint = 560.0,
  });

  final List<AsodyaMetricTile> tiles;
  final double spacing;
  final double compactBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        if (width >= compactBreakpoint) {
          return Row(
            children: <Widget>[
              for (int i = 0; i < tiles.length; i++) ...<Widget>[
                if (i > 0) SizedBox(width: spacing),
                Expanded(child: tiles[i]),
              ],
            ],
          );
        }
        final int cols = width >= 360.0 ? 2 : 1;
        final double itemWidth = cols == 1 ? width : (width - spacing) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final AsodyaMetricTile tile in tiles)
              SizedBox(width: itemWidth, child: tile),
          ],
        );
      },
    );
  }
}
