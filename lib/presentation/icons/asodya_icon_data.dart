import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Compiled Adobe Spectrum 2 workflow icon data on a vector viewBox grid.
///
/// Path strings are compiled directly into Dart constants so icon rendering
/// requires zero runtime asset I/O.
@immutable
class AsodyaIconData {
  /// Canonical Adobe Spectrum 2 icon name (for example `Home`, `Search`).
  final String name;

  /// SVG path `d` commands in viewBox coordinates.
  final List<String> paths;

  /// Width of the icon coordinate grid (20 for Spectrum 2 workflow icons).
  final double viewBoxWidth;

  /// Height of the icon coordinate grid (20 for Spectrum 2 workflow icons).
  final double viewBoxHeight;

  /// Creates an immutable compiled icon descriptor.
  const AsodyaIconData(
    this.name,
    this.paths, {
    this.viewBoxWidth = 20,
    this.viewBoxHeight = 20,
  });

  static final Map<AsodyaIconData, List<Path>> _cache =
      <AsodyaIconData, List<Path>>{};

  /// Memoized Flutter [Path] objects parsed from [paths] in viewBox units.
  List<Path> get parsedPaths => _cache[this] ??= List<Path>.unmodifiable(
        <Path>[for (final String data in paths) parseAsodyaSvgPath(data)],
      );
}

final RegExp _pathTokenPattern = RegExp(
  r'([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)|([A-Za-z])',
);

final RegExp _commandPattern = RegExp(r'^[A-Za-z]$');

/// Parses SVG path `d` commands used by Spectrum 2 icons into a Flutter [Path].
///
/// Supports absolute and relative `M`, `L`, `H`, `V`, `C`, `S`, `Q`, `T`, and
/// `Z` commands using SVG's default non-zero fill rule.
Path parseAsodyaSvgPath(String data) {
  final Path path = Path()..fillType = PathFillType.nonZero;
  final List<String> tokens = _pathTokenPattern
      .allMatches(data)
      .map((RegExpMatch match) => match[0]!)
      .toList(growable: false);

  if (tokens.isEmpty) {
    throw FormatException('SVG path data must not be empty', data);
  }

  int index = 0;
  String command = '';
  double currentX = 0;
  double currentY = 0;
  double startX = 0;
  double startY = 0;
  double? lastCubicControlX;
  double? lastCubicControlY;
  double? lastQuadControlX;
  double? lastQuadControlY;

  bool isCommand(int at) =>
      at < tokens.length && _commandPattern.hasMatch(tokens[at]);

  double nextNumber() {
    if (index >= tokens.length || isCommand(index)) {
      throw FormatException(
        'Expected numeric argument for command $command at token $index',
        data,
      );
    }
    return double.parse(tokens[index++]);
  }

  while (index < tokens.length) {
    if (isCommand(index)) {
      command = tokens[index++];
    } else if (command.isEmpty) {
      throw FormatException('SVG path data must start with a command', data);
    }

    final bool relative = command == command.toLowerCase();
    final double originX = relative ? currentX : 0.0;
    final double originY = relative ? currentY : 0.0;

    switch (command.toUpperCase()) {
      case 'M':
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.moveTo(currentX, currentY);
        startX = currentX;
        startY = currentY;
        lastCubicControlX = null;
        lastCubicControlY = null;
        lastQuadControlX = null;
        lastQuadControlY = null;
        // Subsequent coordinate pairs after moveto are treated as lineto.
        command = relative ? 'l' : 'L';
      case 'L':
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.lineTo(currentX, currentY);
        lastCubicControlX = null;
        lastCubicControlY = null;
        lastQuadControlX = null;
        lastQuadControlY = null;
      case 'H':
        currentX = originX + nextNumber();
        path.lineTo(currentX, currentY);
        lastCubicControlX = null;
        lastCubicControlY = null;
        lastQuadControlX = null;
        lastQuadControlY = null;
      case 'V':
        currentY = originY + nextNumber();
        path.lineTo(currentX, currentY);
        lastCubicControlX = null;
        lastCubicControlY = null;
        lastQuadControlX = null;
        lastQuadControlY = null;
      case 'C':
        final double x1 = originX + nextNumber();
        final double y1 = originY + nextNumber();
        final double x2 = originX + nextNumber();
        final double y2 = originY + nextNumber();
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.cubicTo(x1, y1, x2, y2, currentX, currentY);
        lastCubicControlX = x2;
        lastCubicControlY = y2;
        lastQuadControlX = null;
        lastQuadControlY = null;
      case 'S':
        final double x1 = lastCubicControlX == null
            ? currentX
            : (2 * currentX) - lastCubicControlX;
        final double y1 = lastCubicControlY == null
            ? currentY
            : (2 * currentY) - lastCubicControlY;
        final double x2 = originX + nextNumber();
        final double y2 = originY + nextNumber();
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.cubicTo(x1, y1, x2, y2, currentX, currentY);
        lastCubicControlX = x2;
        lastCubicControlY = y2;
        lastQuadControlX = null;
        lastQuadControlY = null;
      case 'Q':
        final double x1 = originX + nextNumber();
        final double y1 = originY + nextNumber();
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.quadraticBezierTo(x1, y1, currentX, currentY);
        lastQuadControlX = x1;
        lastQuadControlY = y1;
        lastCubicControlX = null;
        lastCubicControlY = null;
      case 'T':
        final double x1 = lastQuadControlX == null
            ? currentX
            : (2 * currentX) - lastQuadControlX;
        final double y1 = lastQuadControlY == null
            ? currentY
            : (2 * currentY) - lastQuadControlY;
        currentX = originX + nextNumber();
        currentY = originY + nextNumber();
        path.quadraticBezierTo(x1, y1, currentX, currentY);
        lastQuadControlX = x1;
        lastQuadControlY = y1;
        lastCubicControlX = null;
        lastCubicControlY = null;
      case 'Z':
        path.close();
        currentX = startX;
        currentY = startY;
        lastCubicControlX = null;
        lastCubicControlY = null;
        lastQuadControlX = null;
        lastQuadControlY = null;
        if (index < tokens.length && !isCommand(index)) {
          throw FormatException('Unexpected numeric token after Z', data);
        }
      default:
        throw FormatException('Unsupported SVG path command "$command"', data);
    }
  }

  return path;
}
