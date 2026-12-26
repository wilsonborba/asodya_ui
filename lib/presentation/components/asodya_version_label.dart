import 'package:flutter/material.dart';

import '../../core/theme/asodya_theme_extension.dart';
import '../../core/theme/asodya_typography.dart';
import 'asodya_truncated_text.dart';

const String _middleDot = '\u00B7';
const Duration _ictOffset = Duration(hours: 7);

final RegExp _forbiddenPrefixPattern = RegExp(
  r'^(release|version|deploy|deployed|updated|build)\b',
  caseSensitive: false,
);

/// Normalizes [version] for canonical single-line version display (Rule 29).
///
/// Strips one optional leading `v`/`V` so callers passing either `0.3.0` or
/// `v0.3.0` render `v0.3.0`. Rejects empty strings, line breaks, and forbidden
/// prefixes such as `Release`, `Version`, `Deploy`, `Deployed`, `Updated`, or
/// `Build`.
String normalizeAsodyaVersion(String version) {
  final String trimmed = version.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(version, 'version', 'Version must not be empty.');
  }
  if (trimmed.contains('\n') || trimmed.contains('\r')) {
    throw ArgumentError.value(
      version,
      'version',
      'Version must not contain line breaks.',
    );
  }
  if (_forbiddenPrefixPattern.hasMatch(trimmed)) {
    throw ArgumentError.value(
      version,
      'version',
      'Version must not include forbidden prefix labels.',
    );
  }
  final String normalized = (trimmed.startsWith('v') || trimmed.startsWith('V'))
      ? trimmed.substring(1).trim()
      : trimmed;
  if (normalized.isEmpty) {
    throw ArgumentError.value(
      version,
      'version',
      'Version must contain a version number after the v prefix.',
    );
  }
  if (_forbiddenPrefixPattern.hasMatch(normalized)) {
    throw ArgumentError.value(
      version,
      'version',
      'Version must not include forbidden prefix labels.',
    );
  }
  return normalized;
}

/// Formats [deployedAt] strictly in ICT (`Asia/Bangkok`, `UTC+07:00`) as
/// `YYYY-MM-DD HH:mm:ss ICT`.
String formatAsodyaIctTimestamp(DateTime deployedAt) {
  final DateTime ict = deployedAt.toUtc().add(_ictOffset);
  final String year = ict.year.toString().padLeft(4, '0');
  final String month = ict.month.toString().padLeft(2, '0');
  final String day = ict.day.toString().padLeft(2, '0');
  final String hour = ict.hour.toString().padLeft(2, '0');
  final String minute = ict.minute.toString().padLeft(2, '0');
  final String second = ict.second.toString().padLeft(2, '0');
  return '$year-$month-$day $hour:$minute:$second ICT';
}

/// Formats canonical single-line version text matching Rule 29:
/// `v{version} · YYYY-MM-DD HH:mm:ss ICT`.
String formatAsodyaVersionLabel({
  required String version,
  required DateTime deployedAt,
}) {
  final String normalized = normalizeAsodyaVersion(version);
  return 'v$normalized $_middleDot ${formatAsodyaIctTimestamp(deployedAt)}';
}

/// Canonical single-line version label widget matching Rule 29.
///
/// Renders strictly `v{version} · YYYY-MM-DD HH:mm:ss ICT` on one single line
/// with zero extra prefixes (`Release`, `Version`, `Deploy`, `Deployed`,
/// `Updated`, `Build`), while preserving [version] and [deployedAt] as separate
/// machine-readable fields.
class AsodyaVersionLabel extends StatelessWidget {
  AsodyaVersionLabel({
    super.key,
    required this.version,
    required this.deployedAt,
    this.style,
    this.textAlign,
  }) : _formatted = formatAsodyaVersionLabel(
          version: version,
          deployedAt: deployedAt,
        );

  /// Convenience constructor accepting an RFC 3339 / ISO 8601 deployment
  /// timestamp such as `2026-12-15T18:40:28+07:00`.
  factory AsodyaVersionLabel.fromIso({
    Key? key,
    required String version,
    required String deployedAtIso,
    TextStyle? style,
    TextAlign? textAlign,
  }) {
    return AsodyaVersionLabel(
      key: key,
      version: version,
      deployedAt: DateTime.parse(deployedAtIso),
      style: style,
      textAlign: textAlign,
    );
  }

  /// Machine-readable release version string (for example `0.3.0`).
  final String version;

  /// Machine-readable deployment instant.
  final DateTime deployedAt;

  final TextStyle? style;
  final TextAlign? textAlign;
  final String _formatted;

  /// Exact formatted single-line display string.
  String get formattedText => _formatted;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final TextStyle resolvedStyle = AsodyaTypography.monoStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: ext.colors.inkMuted,
    ).merge(style);

    return AsodyaTruncatedText(
      _formatted,
      style: resolvedStyle,
      textAlign: textAlign,
      semanticLabel: _formatted,
    );
  }
}
