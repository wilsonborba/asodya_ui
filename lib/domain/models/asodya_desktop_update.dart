/// Models and configuration for `AS3.DESKTOP.AUTOUPDATE.01` Linux and macOS
/// in-app self-updates across Asodya desktop applications.
library;

import 'package:flutter/foundation.dart';

/// Supported desktop self-update platforms.
enum AsodyaDesktopPlatform {
  linux('linux-x64'),
  macos('macos');

  const AsodyaDesktopPlatform(this.apiSegment);
  final String apiSegment;
}

/// Ordered stages emitted while applying a desktop self-update.
enum AsodyaDesktopUpdateStage {
  downloading,
  verifying,
  extracting,
  installing,
  restarting,
}

/// Outcome of [AsodyaDesktopUpdater.installAndRestart].
enum AsodyaDesktopInstallOutcome {
  /// The new version was verified, staged, swapped (or scheduled to swap on
  /// exit), and relaunched.
  restarted,

  /// The running macOS bundle sat on a read-only mount or non-writable folder,
  /// so the verified downloaded installer was opened cleanly as a fallback.
  openedVerifiedInstallerFallback,
}

/// Live progress snapshot reported during an in-app desktop update.
@immutable
class AsodyaDesktopUpdateProgress {
  const AsodyaDesktopUpdateProgress(
    this.stage, {
    this.receivedBytes = 0,
    this.totalBytes,
  });

  final AsodyaDesktopUpdateStage stage;
  final int receivedBytes;
  final int? totalBytes;

  double? get fraction {
    final int? total = totalBytes;
    if (stage != AsodyaDesktopUpdateStage.downloading ||
        total == null ||
        total <= 0) {
      return null;
    }
    return (receivedBytes / total).clamp(0.0, 1.0);
  }
}

typedef AsodyaDesktopUpdateProgressCallback =
    void Function(AsodyaDesktopUpdateProgress progress);

/// Verified release metadata returned by `api.asodya.com`.
@immutable
class AsodyaDesktopRelease {
  const AsodyaDesktopRelease({
    required this.platform,
    required this.version,
    required this.filename,
    required this.downloadUrl,
    required this.sha256,
    required this.sizeBytes,
    this.buildNumber,
  });

  final AsodyaDesktopPlatform platform;
  final String version;
  final String? buildNumber;
  final String filename;
  final Uri downloadUrl;
  final String sha256;
  final int sizeBytes;
}

/// Result of checking whether a newer desktop release is available.
@immutable
class AsodyaDesktopUpdateCheck {
  const AsodyaDesktopUpdateCheck({
    required this.currentVersion,
    required this.updateAvailable,
    this.release,
  });

  final String currentVersion;
  final bool updateAvailable;
  final AsodyaDesktopRelease? release;
}

/// Application-specific parameters for [AsodyaDesktopUpdater].
@immutable
class AsodyaDesktopUpdateConfig {
  const AsodyaDesktopUpdateConfig({
    required this.appSlug,
    required this.linuxExecutableName,
    required this.macosBundleId,
    required this.macosAppBundleName,
    this.linuxLauncherName,
    this.linuxIconEnvVar,
    this.linuxIconRelativePath,
    this.apiBaseUrl = 'https://api.asodya.com',
    this.linuxMetadataPath,
    this.macosMetadataPath,
  });

  /// Canonical Asodya app slug (`tasks`, `annotations`, `certifications`, `cortex`).
  final String appSlug;

  /// Executable name inside `bundle/` in the Linux `.tar.gz` archive.
  final String linuxExecutableName;

  /// Launcher filename in `~/.local/bin/` (defaults to [appSlug]).
  final String? linuxLauncherName;

  /// Optional environment variable exported by the generated Linux launcher.
  final String? linuxIconEnvVar;

  /// Optional relative path inside `current/bundle/` for [linuxIconEnvVar].
  final String? linuxIconRelativePath;

  /// Expected macOS `CFBundleIdentifier` verified before swapping `.app`.
  final String macosBundleId;

  /// Expected macOS `.app` bundle directory name (e.g. `Tasks.app`).
  final String macosAppBundleName;

  /// Gateway base URL (must be HTTPS).
  final String apiBaseUrl;

  /// Optional override for Linux metadata path.
  final String? linuxMetadataPath;

  /// Optional override for macOS metadata path.
  final String? macosMetadataPath;

  String get effectiveLinuxLauncherName => linuxLauncherName ?? appSlug;

  Uri metadataUriFor(AsodyaDesktopPlatform platform) {
    final Uri base = Uri.parse(apiBaseUrl);
    final String path = switch (platform) {
      AsodyaDesktopPlatform.linux =>
        linuxMetadataPath ?? '/apps/$appSlug/v1/downloads/linux-x64',
      AsodyaDesktopPlatform.macos =>
        macosMetadataPath ?? '/apps/$appSlug/v1/downloads/macos',
    };
    return base.replace(path: path);
  }
}

/// Compares semantic versions such as `1.5.3`, `v1.5.3+11`, and `2.17.2`.
/// Returns positive if [remote] is newer than [current], `0` if equal, negative
/// if [remote] is older.
int compareAsodyaSemver(String remote, String current) {
  (List<int>, int) parse(String raw) {
    String clean = raw.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) {
      clean = clean.substring(1);
    }
    int build = 0;
    final int plus = clean.indexOf('+');
    if (plus >= 0) {
      build = int.tryParse(clean.substring(plus + 1).trim()) ?? 0;
      clean = clean.substring(0, plus);
    }
    final int dash = clean.indexOf('-');
    if (dash >= 0) {
      clean = clean.substring(0, dash);
    }
    final List<int> parts = clean
        .split('.')
        .map((String seg) => int.tryParse(seg.trim()) ?? 0)
        .toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return (parts, build);
  }

  final (List<int> a, int aBuild) = parse(remote);
  final (List<int> b, int bBuild) = parse(current);
  final int len = a.length > b.length ? a.length : b.length;
  for (int i = 0; i < len; i++) {
    final int av = i < a.length ? a[i] : 0;
    final int bv = i < b.length ? b[i] : 0;
    if (av != bv) {
      return av.compareTo(bv);
    }
  }
  if (aBuild > 0 && bBuild > 0 && aBuild != bBuild) {
    return aBuild.compareTo(bBuild);
  }
  return 0;
}

/// Resolves relative or absolute HTTPS download paths returned by Asodya APIs.
Uri resolveAsodyaDownloadUri({
  required String apiBaseUrl,
  required String appSlug,
  required String rawPathOrUrl,
}) {
  final String trimmed = rawPathOrUrl.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Download path is empty.');
  }
  if (trimmed.startsWith('https://')) {
    return Uri.parse(trimmed);
  }
  if (trimmed.startsWith('http://')) {
    throw const FormatException('Insecure HTTP download URLs are disallowed.');
  }
  final Uri base = Uri.parse(apiBaseUrl);
  if (base.scheme != 'https') {
    throw const FormatException('API base URL must use HTTPS.');
  }
  if (trimmed.startsWith('/apps/')) {
    return base.replace(path: trimmed);
  }
  final String suffix = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return base.replace(path: '/apps/$appSlug/v1$suffix');
}

/// Parses download metadata envelopes across all Asodya app APIs (both Option 2
/// `{ "data": { ... } }` and direct JSON payloads).
AsodyaDesktopRelease? parseAsodyaDesktopRelease({
  required Map<String, dynamic> decoded,
  required AsodyaDesktopPlatform platform,
  required AsodyaDesktopUpdateConfig config,
}) {
  final Object? rawData = decoded['data'];
  final Map<String, dynamic> payload = rawData is Map<String, dynamic>
      ? rawData
      : decoded;

  if (payload['available'] != true) {
    return null;
  }
  final String version = '${payload['version'] ?? ''}'.trim();
  final String rawUrl =
      '${payload['download_url'] ?? payload['download_path'] ?? ''}'.trim();
  final String sha = '${payload['sha256'] ?? ''}'.trim().toLowerCase();
  final Object? rawSize = payload['size_bytes'];
  final int sizeBytes = rawSize is int
      ? rawSize
      : (rawSize is num ? rawSize.toInt() : 0);

  if (version.isEmpty ||
      rawUrl.isEmpty ||
      sizeBytes <= 0 ||
      sizeBytes > 1024 * 1024 * 1024 ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
    throw const FormatException('Release metadata is missing verified fields.');
  }

  final Uri downloadUri = resolveAsodyaDownloadUri(
    apiBaseUrl: config.apiBaseUrl,
    appSlug: config.appSlug,
    rawPathOrUrl: rawUrl,
  );
  final String rawFilename = '${payload['filename'] ?? ''}'.trim();
  final String filename = rawFilename.isNotEmpty
      ? rawFilename
      : (downloadUri.pathSegments.isNotEmpty
            ? downloadUri.pathSegments.last
            : '${config.appSlug}-${platform.apiSegment}');
  final String? buildNum = payload['build_number']?.toString().trim();

  return AsodyaDesktopRelease(
    platform: platform,
    version: version,
    buildNumber: (buildNum != null && buildNum.isNotEmpty) ? buildNum : null,
    filename: filename,
    downloadUrl: downloadUri,
    sha256: sha,
    sizeBytes: sizeBytes,
  );
}
