import 'package:flutter/widgets.dart';

import 'asodya_icon_data.dart';

/// Renders a compiled [AsodyaIconData] vector icon using [CustomPainter].
///
/// Inherits [size], [color], and opacity from the ambient [IconTheme] when
/// explicit overrides are not supplied. Renders cleanly at 16px, 20px, 24px,
/// and custom dimensions with zero runtime asset I/O.
class AsodyaIcon extends StatelessWidget {
  /// Compiled Spectrum 2 vector icon to render.
  final AsodyaIconData icon;

  /// Square icon dimension in logical pixels. Defaults to [IconThemeData.size]
  /// or `20.0`.
  final double? size;

  /// Fill color of the icon. Defaults to [IconThemeData.color] or opaque black.
  final Color? color;

  /// Accessibility label announced by screen readers.
  ///
  /// Leave `null` when an adjacent visible text label already describes the
  /// control.
  final String? semanticLabel;

  /// Creates an [AsodyaIcon] widget.
  const AsodyaIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final double dimension = size ?? iconTheme.size ?? 20.0;
    final Color baseColor = color ?? iconTheme.color ?? const Color(0xFF000000);
    final double opacity = color != null ? 1.0 : (iconTheme.opacity ?? 1.0);
    final Color resolvedColor = opacity == 1.0
        ? baseColor
        : baseColor.withValues(alpha: baseColor.a * opacity);

    final Widget painted = SizedBox.square(
      dimension: dimension,
      child: CustomPaint(
        painter: _AsodyaIconPainter(icon: icon, color: resolvedColor),
      ),
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }

    return Semantics(
      label: semanticLabel,
      image: true,
      child: painted,
    );
  }
}

class _AsodyaIconPainter extends CustomPainter {
  final AsodyaIconData icon;
  final Color color;

  const _AsodyaIconPainter({required this.icon, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || icon.viewBoxWidth <= 0 || icon.viewBoxHeight <= 0) {
      return;
    }

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.scale(
      size.width / icon.viewBoxWidth,
      size.height / icon.viewBoxHeight,
    );
    for (final Path path in icon.parsedPaths) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AsodyaIconPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
