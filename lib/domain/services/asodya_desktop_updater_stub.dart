/// Web and non-IO stub implementation for [AsodyaDesktopUpdater].
library;

import 'package:http/http.dart' as http;

import '../models/asodya_desktop_update.dart';
import 'asodya_desktop_updater.dart';

AsodyaDesktopUpdater createAsodyaDesktopUpdater() =>
    const _StubAsodyaDesktopUpdater();

final class _StubAsodyaDesktopUpdater implements AsodyaDesktopUpdater {
  const _StubAsodyaDesktopUpdater();

  @override
  bool get supported => false;

  @override
  AsodyaDesktopPlatform? get currentPlatform => null;

  @override
  Future<AsodyaDesktopUpdateCheck> checkForUpdate({
    required AsodyaDesktopUpdateConfig config,
    required String currentVersion,
    http.Client? client,
  }) async {
    return AsodyaDesktopUpdateCheck(
      currentVersion: currentVersion,
      updateAvailable: false,
    );
  }

  @override
  Future<AsodyaDesktopInstallOutcome> installAndRestart({
    required AsodyaDesktopUpdateConfig config,
    required AsodyaDesktopRelease release,
    AsodyaDesktopUpdateProgressCallback? onProgress,
    http.Client? client,
  }) async {
    throw UnsupportedError(
      'In-app desktop self-updates are only supported on Linux and macOS.',
    );
  }

  @override
  Future<bool> migrateMacosSandboxDataIfNeeded({
    required String macosBundleId,
    required String appSupportSubdir,
  }) async {
    return false;
  }
}
