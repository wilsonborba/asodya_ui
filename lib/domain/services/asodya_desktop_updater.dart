/// Canonical desktop self-updater (`AS3.DESKTOP.AUTOUPDATE.01`) shared by all
/// Asodya Flutter desktop applications on Linux and macOS.
library;

import 'package:http/http.dart' as http;

import '../models/asodya_desktop_update.dart';
import 'asodya_desktop_updater_stub.dart'
    if (dart.library.io) 'asodya_desktop_updater_io.dart'
    as impl;

/// Abstract desktop updater. Implemented on Linux and macOS IO targets and
/// disabled (`supported == false`) on Web, Android, and iOS/iPadOS.
abstract interface class AsodyaDesktopUpdater {
  factory AsodyaDesktopUpdater() => impl.createAsodyaDesktopUpdater();

  /// True strictly on Linux and macOS desktop builds.
  bool get supported;

  /// Active desktop platform, or `null` on Web/mobile.
  AsodyaDesktopPlatform? get currentPlatform;

  /// Checks `api.asodya.com` for a newer desktop release.
  Future<AsodyaDesktopUpdateCheck> checkForUpdate({
    required AsodyaDesktopUpdateConfig config,
    required String currentVersion,
    http.Client? client,
  });

  /// Downloads, SHA-256 verifies, atomically swaps, and restarts the updated
  /// Linux or macOS desktop application.
  Future<AsodyaDesktopInstallOutcome> installAndRestart({
    required AsodyaDesktopUpdateConfig config,
    required AsodyaDesktopRelease release,
    AsodyaDesktopUpdateProgressCallback? onProgress,
    http.Client? client,
  });

  /// On non-sandboxed macOS builds, copies legacy local application data from
  /// `~/Library/Containers/<bundleId>/Data/Library/Application Support/<subdir>`
  /// into `~/Library/Application Support/<subdir>` when the destination is
  /// empty so upgrading from sandboxed builds preserves user data.
  Future<bool> migrateMacosSandboxDataIfNeeded({
    required String macosBundleId,
    required String appSupportSubdir,
  });
}
