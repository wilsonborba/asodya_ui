/// Linux and macOS IO implementation of [AsodyaDesktopUpdater] obeying
/// `AS3.DESKTOP.AUTOUPDATE.01`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../models/asodya_desktop_update.dart';
import 'asodya_desktop_updater.dart';

AsodyaDesktopUpdater createAsodyaDesktopUpdater() => IoAsodyaDesktopUpdater();

typedef DesktopExitCallback = void Function(int code);
typedef DesktopDetachedStartCallback =
    Future<void> Function(String executable, List<String> arguments);

/// Concrete IO updater supporting Linux `.tar.gz` and macOS `.dmg`/`.zip`
/// atomic self-updates with SHA-256 verification and automatic restart.
final class IoAsodyaDesktopUpdater implements AsodyaDesktopUpdater {
  IoAsodyaDesktopUpdater({
    AsodyaDesktopPlatform? platformOverride,
    String? resolvedExecutableOverride,
    Map<String, String>? environmentOverride,
    DesktopExitCallback? exitCallback,
    DesktopDetachedStartCallback? detachedStartCallback,
  }) : _platformOverride = platformOverride,
       _resolvedExecutableOverride = resolvedExecutableOverride,
       _environmentOverride = environmentOverride,
       _exitCallback = exitCallback ?? exit,
       _detachedStartCallback =
           detachedStartCallback ?? _defaultDetachedStart;

  final AsodyaDesktopPlatform? _platformOverride;
  final String? _resolvedExecutableOverride;
  final Map<String, String>? _environmentOverride;
  final DesktopExitCallback _exitCallback;
  final DesktopDetachedStartCallback _detachedStartCallback;

  static Future<void> _defaultDetachedStart(
    String executable,
    List<String> arguments,
  ) async {
    await Process.start(
      executable,
      arguments,
      mode: ProcessStartMode.detached,
    );
  }

  Map<String, String> get _env => _environmentOverride ?? Platform.environment;

  String get _resolvedExec =>
      _resolvedExecutableOverride ?? Platform.resolvedExecutable;

  @override
  AsodyaDesktopPlatform? get currentPlatform {
    if (_platformOverride != null) {
      return _platformOverride;
    }
    if (Platform.isLinux) {
      return AsodyaDesktopPlatform.linux;
    }
    if (Platform.isMacOS) {
      return AsodyaDesktopPlatform.macos;
    }
    return null;
  }

  @override
  bool get supported => currentPlatform != null;

  @override
  Future<AsodyaDesktopUpdateCheck> checkForUpdate({
    required AsodyaDesktopUpdateConfig config,
    required String currentVersion,
    http.Client? client,
  }) async {
    final AsodyaDesktopPlatform? platform = currentPlatform;
    if (platform == null) {
      return AsodyaDesktopUpdateCheck(
        currentVersion: currentVersion,
        updateAvailable: false,
      );
    }

    String effectiveCurrent = currentVersion.trim();
    if (platform == AsodyaDesktopPlatform.linux) {
      try {
        final Directory bundleRoot = Directory(_resolvedExec).parent.parent;
        final File versionFile = File('${bundleRoot.path}/VERSION');
        if (await versionFile.exists()) {
          final String text = (await versionFile.readAsString()).trim();
          if (text.isNotEmpty) {
            effectiveCurrent = text;
          }
        }
      } catch (_) {
        // Fall back to compiled currentVersion.
      }
    }

    final http.Client httpClient = client ?? http.Client();
    final bool ownClient = client == null;
    try {
      final Uri metadataUri = config.metadataUriFor(platform);
      final http.Response response = await httpClient
          .get(metadataUri, headers: const <String, String>{'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw StateError(
          'Update check failed with HTTP ${response.statusCode}.',
        );
      }
      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid release metadata JSON.');
      }
      final AsodyaDesktopRelease? release = parseAsodyaDesktopRelease(
        decoded: decoded,
        platform: platform,
        config: config,
      );
      if (release == null) {
        return AsodyaDesktopUpdateCheck(
          currentVersion: effectiveCurrent,
          updateAvailable: false,
        );
      }
      final bool newer =
          compareAsodyaSemver(release.version, effectiveCurrent) > 0;
      return AsodyaDesktopUpdateCheck(
        currentVersion: effectiveCurrent,
        updateAvailable: newer,
        release: release,
      );
    } finally {
      if (ownClient) {
        httpClient.close();
      }
    }
  }

  @override
  Future<AsodyaDesktopInstallOutcome> installAndRestart({
    required AsodyaDesktopUpdateConfig config,
    required AsodyaDesktopRelease release,
    AsodyaDesktopUpdateProgressCallback? onProgress,
    http.Client? client,
  }) async {
    final AsodyaDesktopPlatform? platform = currentPlatform;
    if (platform == null) {
      throw UnsupportedError(
        'In-app desktop self-updates are only supported on Linux and macOS.',
      );
    }
    if (release.platform != platform) {
      throw StateError(
        'Release platform ${release.platform.apiSegment} does not match '
        'running platform ${platform.apiSegment}.',
      );
    }
    if (release.downloadUrl.scheme != 'https' ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(release.sha256.toLowerCase())) {
      throw StateError('Missing verified HTTPS download metadata.');
    }

    return switch (platform) {
      AsodyaDesktopPlatform.linux => _installLinuxAndRestart(
        config: config,
        release: release,
        onProgress: onProgress,
        client: client,
      ),
      AsodyaDesktopPlatform.macos => _installMacosAndRestart(
        config: config,
        release: release,
        onProgress: onProgress,
        client: client,
      ),
    };
  }

  Future<AsodyaDesktopInstallOutcome> _installLinuxAndRestart({
    required AsodyaDesktopUpdateConfig config,
    required AsodyaDesktopRelease release,
    AsodyaDesktopUpdateProgressCallback? onProgress,
    http.Client? client,
  }) async {
    final String? home = _env['HOME'];
    if (home == null || home.isEmpty) {
      throw StateError('HOME directory is not set.');
    }
    final String? xdgData = _env['XDG_DATA_HOME'];
    final String dataHome = (xdgData != null && xdgData.isNotEmpty)
        ? xdgData
        : '$home/.local/share';
    final String appHome = '$dataHome/${config.appSlug}';
    final String? xdgBin = _env['XDG_BIN_HOME'];
    final String binHome = (xdgBin != null && xdgBin.isNotEmpty)
        ? xdgBin
        : '$home/.local/bin';

    final Directory tempDir = await Directory.systemTemp.createTemp(
      'asodya-${config.appSlug}-update-',
    );
    try {
      final File archiveFile = File(
        '${tempDir.path}/${config.appSlug}-linux-x64.tar.gz',
      );
      final http.Client httpClient = client ?? http.Client();
      final bool ownClient = client == null;
      try {
        await downloadVerifiedDesktopRelease(
          client: httpClient,
          url: release.downloadUrl,
          target: archiveFile,
          expectedSha256: release.sha256,
          expectedBytes: release.sizeBytes,
          onProgress: onProgress,
        );
      } finally {
        if (ownClient) {
          httpClient.close();
        }
      }

      onProgress?.call(
        const AsodyaDesktopUpdateProgress(AsodyaDesktopUpdateStage.extracting),
      );
      final ProcessResult listResult = await Process.run('tar', <String>[
        '-tvzf',
        archiveFile.path,
      ]);
      if (listResult.exitCode != 0) {
        throw StateError('Downloaded archive could not be inspected.');
      }
      validateLinuxTarListing(listResult.stdout as String);

      await Directory(appHome).create(recursive: true);
      final String currentPath = '$appHome/current';
      if (await Link(currentPath).exists()) {
        throw StateError('Refusing to replace symlink application directory.');
      }

      final String stagePath = '$appHome/.stage.$pid';
      final String previousPath = '$appHome/.previous.$pid';
      final Directory stageDir = Directory(stagePath);
      if (await stageDir.exists()) {
        await stageDir.delete(recursive: true);
      }
      await stageDir.create(recursive: true);

      try {
        final ProcessResult extractResult = await Process.run('tar', <String>[
          '--no-same-owner',
          '--no-same-permissions',
          '-xzf',
          archiveFile.path,
          '-C',
          stagePath,
        ]);
        if (extractResult.exitCode != 0) {
          throw StateError('Archive extraction failed.');
        }
        final File binary = File(
          '$stagePath/bundle/${config.linuxExecutableName}',
        );
        final Directory assetsDir = Directory(
          '$stagePath/bundle/data/flutter_assets',
        );
        if (!await binary.exists() || !await assetsDir.exists()) {
          throw StateError('Release archive is incomplete.');
        }
        await Process.run('chmod', <String>['0755', binary.path]);
        await File('$stagePath/.asodya-installed').writeAsString('in-app\n');

        onProgress?.call(
          const AsodyaDesktopUpdateProgress(
            AsodyaDesktopUpdateStage.installing,
          ),
        );
        final Directory currentDir = Directory(currentPath);
        final Directory previousDir = Directory(previousPath);
        final bool hadCurrent = await currentDir.exists();
        if (hadCurrent) {
          if (await previousDir.exists()) {
            await previousDir.delete(recursive: true);
          }
          await currentDir.rename(previousPath);
        }
        try {
          await stageDir.rename(currentPath);
        } catch (_) {
          if (hadCurrent && await previousDir.exists()) {
            await previousDir.rename(currentPath);
          }
          rethrow;
        }
        if (await previousDir.exists()) {
          await previousDir.delete(recursive: true);
        }
      } catch (_) {
        if (await stageDir.exists()) {
          await stageDir.delete(recursive: true);
        }
        rethrow;
      }

      await Directory(binHome).create(recursive: true);
      final File launcherFile = File(
        '$binHome/${config.effectiveLinuxLauncherName}',
      );
      if (!await launcherFile.exists() ||
          _isManagedAsodyaLauncher(await launcherFile.readAsString())) {
        final StringBuffer script = StringBuffer()
          ..writeln('#!/usr/bin/env bash')
          ..writeln('# ASODYA_USER_LAUNCHER')
          ..writeln('set -euo pipefail');
        if (config.linuxIconEnvVar != null &&
            config.linuxIconRelativePath != null) {
          script.writeln(
            'export ${config.linuxIconEnvVar}='
            '"\${XDG_DATA_HOME:-\$HOME/.local/share}/${config.appSlug}/current/bundle/${config.linuxIconRelativePath}"',
          );
        }
        script.writeln(
          'exec "\${XDG_DATA_HOME:-\$HOME/.local/share}/${config.appSlug}/current/bundle/${config.linuxExecutableName}" "\$@"',
        );
        await launcherFile.writeAsString(script.toString());
        await Process.run('chmod', <String>['0755', launcherFile.path]);
      }

      // Release temp archive before exit(0), which bypasses Dart finally blocks.
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
      onProgress?.call(
        const AsodyaDesktopUpdateProgress(AsodyaDesktopUpdateStage.restarting),
      );
      final String launchExec = File(
        '$currentPath/bundle/${config.linuxExecutableName}',
      ).path;
      await _detachedStartCallback(launchExec, const <String>[]);
      _exitCallback(0);
      return AsodyaDesktopInstallOutcome.restarted;
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  Future<AsodyaDesktopInstallOutcome> _installMacosAndRestart({
    required AsodyaDesktopUpdateConfig config,
    required AsodyaDesktopRelease release,
    AsodyaDesktopUpdateProgressCallback? onProgress,
    http.Client? client,
  }) async {
    final Directory tempDir = await Directory.systemTemp.createTemp(
      'asodya-${config.appSlug}-macos-update-',
    );
    final bool isDmg =
        release.filename.toLowerCase().endsWith('.dmg') ||
        release.downloadUrl.path.toLowerCase().endsWith('.dmg');
    final String downloadName = release.filename.isNotEmpty
        ? release.filename
        : (isDmg
              ? '${config.appSlug}-macos.dmg'
              : '${config.appSlug}-macos.zip');
    final File archiveFile = File('${tempDir.path}/$downloadName');

    try {
      final http.Client httpClient = client ?? http.Client();
      final bool ownClient = client == null;
      try {
        await downloadVerifiedDesktopRelease(
          client: httpClient,
          url: release.downloadUrl,
          target: archiveFile,
          expectedSha256: release.sha256,
          expectedBytes: release.sizeBytes,
          onProgress: onProgress,
        );
      } finally {
        if (ownClient) {
          httpClient.close();
        }
      }

      final Directory? runningApp = resolveRunningMacosAppBundle(_resolvedExec);
      final bool canSwapInPlace =
          runningApp != null && await _isWritableMacosParent(runningApp);
      if (!canSwapInPlace) {
        // Fallback when running from a read-only DMG mount (/Volumes/...) or a
        // non-writable directory: keep verified download in ~/Downloads and open it.
        final String? home = _env['HOME'];
        final File openedFile;
        if (home != null && home.isNotEmpty) {
          final Directory downloadsDir = Directory('$home/Downloads');
          await downloadsDir.create(recursive: true);
          final File dest = File('${downloadsDir.path}/$downloadName');
          if (await dest.exists()) {
            await dest.delete();
          }
          await archiveFile.copy(dest.path);
          openedFile = dest;
        } else {
          openedFile = archiveFile;
        }
        final ProcessResult openRes = await Process.run('open', <String>[
          openedFile.path,
        ]);
        if (openRes.exitCode != 0) {
          throw StateError('Could not open verified macOS installer.');
        }
        return AsodyaDesktopInstallOutcome.openedVerifiedInstallerFallback;
      }

      onProgress?.call(
        const AsodyaDesktopUpdateProgress(AsodyaDesktopUpdateStage.extracting),
      );
      final Directory parentDir = runningApp.parent;
      final String stageAppPath =
          '${parentDir.path}/.${config.macosAppBundleName}.stage.$pid';
      final String previousAppPath =
          '${parentDir.path}/.${config.macosAppBundleName}.previous.$pid';
      final Directory stageAppDir = Directory(stageAppPath);
      if (await stageAppDir.exists()) {
        await stageAppDir.delete(recursive: true);
      }

      try {
        if (isDmg) {
          await _extractMacosAppFromDmg(
            dmgFile: archiveFile,
            tempDir: tempDir,
            expectedBundleName: config.macosAppBundleName,
            expectedBundleId: config.macosBundleId,
            stageAppPath: stageAppPath,
          );
        } else {
          await _extractMacosAppFromZip(
            zipFile: archiveFile,
            tempDir: tempDir,
            expectedBundleName: config.macosAppBundleName,
            expectedBundleId: config.macosBundleId,
            stageAppPath: stageAppPath,
          );
        }

        final Directory macosExecDir = Directory(
          '$stageAppPath/Contents/MacOS',
        );
        if (!await macosExecDir.exists() ||
            (await macosExecDir.list().toList()).isEmpty) {
          throw StateError('Staged macOS application bundle is incomplete.');
        }

        onProgress?.call(
          const AsodyaDesktopUpdateProgress(
            AsodyaDesktopUpdateStage.installing,
          ),
        );
        final String scriptContent = buildMacosAtomicSwapScript(
          targetPid: pid,
          targetAppPath: runningApp.path,
          stageAppPath: stageAppPath,
          previousAppPath: previousAppPath,
        );
        final File swapScript = File(
          '${Directory.systemTemp.path}/asodya-macos-swap-${config.appSlug}-$pid.sh',
        );
        await swapScript.writeAsString(scriptContent);
        await Process.run('chmod', <String>['0700', swapScript.path]);

        // Clean up temp download before exit(0).
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
        onProgress?.call(
          const AsodyaDesktopUpdateProgress(
            AsodyaDesktopUpdateStage.restarting,
          ),
        );
        await _detachedStartCallback('/bin/sh', <String>[swapScript.path]);
        _exitCallback(0);
        return AsodyaDesktopInstallOutcome.restarted;
      } catch (_) {
        if (await stageAppDir.exists()) {
          await stageAppDir.delete(recursive: true);
        }
        rethrow;
      }
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  Future<void> _extractMacosAppFromDmg({
    required File dmgFile,
    required Directory tempDir,
    required String expectedBundleName,
    required String expectedBundleId,
    required String stageAppPath,
  }) async {
    final Directory mountDir = Directory('${tempDir.path}/mnt');
    await mountDir.create(recursive: true);
    final ProcessResult attach = await Process.run('hdiutil', <String>[
      'attach',
      '-quiet',
      '-readonly',
      '-nobrowse',
      '-noautoopen',
      '-mountpoint',
      mountDir.path,
      dmgFile.path,
    ]);
    if (attach.exitCode != 0) {
      throw StateError('Failed to mount verified macOS disk image.');
    }
    try {
      final Directory sourceApp = await _locateAndVerifyMacosApp(
        searchRoot: mountDir,
        expectedBundleName: expectedBundleName,
        expectedBundleId: expectedBundleId,
      );
      final ProcessResult copyRes = await Process.run('ditto', <String>[
        sourceApp.path,
        stageAppPath,
      ]);
      if (copyRes.exitCode != 0) {
        throw StateError('Failed to stage updated macOS application.');
      }
    } finally {
      await Process.run('hdiutil', <String>[
        'detach',
        '-quiet',
        mountDir.path,
      ]);
    }
  }

  Future<void> _extractMacosAppFromZip({
    required File zipFile,
    required Directory tempDir,
    required String expectedBundleName,
    required String expectedBundleId,
    required String stageAppPath,
  }) async {
    final Directory extractDir = Directory('${tempDir.path}/unzipped');
    await extractDir.create(recursive: true);
    final ProcessResult unzip = await Process.run('ditto', <String>[
      '-x',
      '-k',
      zipFile.path,
      extractDir.path,
    ]);
    if (unzip.exitCode != 0) {
      throw StateError('Failed to extract verified macOS archive.');
    }
    final Directory sourceApp = await _locateAndVerifyMacosApp(
      searchRoot: extractDir,
      expectedBundleName: expectedBundleName,
      expectedBundleId: expectedBundleId,
    );
    final ProcessResult copyRes = await Process.run('ditto', <String>[
      sourceApp.path,
      stageAppPath,
    ]);
    if (copyRes.exitCode != 0) {
      throw StateError('Failed to stage updated macOS application.');
    }
  }

  Future<Directory> _locateAndVerifyMacosApp({
    required Directory searchRoot,
    required String expectedBundleName,
    required String expectedBundleId,
  }) async {
    Directory? candidate = Directory('${searchRoot.path}/$expectedBundleName');
    if (!await candidate.exists()) {
      candidate = null;
      await for (final FileSystemEntity entity in searchRoot.list()) {
        if (entity is Directory && entity.path.endsWith('.app')) {
          candidate = entity;
          break;
        }
      }
    }
    if (candidate == null || !await candidate.exists()) {
      throw StateError('Updated macOS bundle $expectedBundleName not found.');
    }
    final File infoPlist = File('${candidate.path}/Contents/Info.plist');
    if (!await infoPlist.exists()) {
      throw StateError('Updated macOS bundle is missing Info.plist.');
    }
    final ProcessResult plistCheck = await Process.run(
      '/usr/libexec/PlistBuddy',
      <String>['-c', 'Print :CFBundleIdentifier', infoPlist.path],
    );
    if (plistCheck.exitCode != 0) {
      throw StateError('Could not verify macOS bundle identifier.');
    }
    final String actualBundleId = (plistCheck.stdout as String).trim();
    if (actualBundleId != expectedBundleId) {
      throw StateError(
        'Unexpected macOS bundle identifier: $actualBundleId '
        '(expected $expectedBundleId).',
      );
    }
    return candidate;
  }

  Future<bool> _isWritableMacosParent(Directory appDir) async {
    if (appDir.path.startsWith('/Volumes/')) {
      return false;
    }
    final Directory parent = appDir.parent;
    if (!await parent.exists()) {
      return false;
    }
    final File probe = File('${parent.path}/.asodya-write-probe.$pid');
    try {
      await probe.writeAsString('ok');
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> migrateMacosSandboxDataIfNeeded({
    required String macosBundleId,
    required String appSupportSubdir,
  }) async {
    if (currentPlatform != AsodyaDesktopPlatform.macos) {
      return false;
    }
    final String? home = _env['HOME'];
    if (home == null || home.isEmpty) {
      return false;
    }
    return migrateMacosSandboxDirectory(
      homeDir: home,
      macosBundleId: macosBundleId,
      appSupportSubdir: appSupportSubdir,
    );
  }
}

bool _isManagedAsodyaLauncher(String contents) {
  return contents.contains('ASODYA_USER_LAUNCHER') ||
      contents.contains('ASODYA_ANNOTATIONS_USER_LAUNCHER');
}

/// Validates every line of `tar -tvzf` output to block symlinks, device nodes,
/// absolute paths, and parent directory traversal.
void validateLinuxTarListing(String tarListOutput) {
  final Iterable<String> listing = tarListOutput
      .split('\n')
      .where((String line) => line.trim().isNotEmpty);
  bool sawEntry = false;
  for (final String line in listing) {
    sawEntry = true;
    final String kind = line[0];
    if (kind != '-' && kind != 'd') {
      throw StateError('Links and special files are disallowed in archive.');
    }
    final List<String> parts = line.trim().split(RegExp(r'\s+'));
    final String member = parts.isEmpty ? '' : parts.last;
    if (member.isEmpty ||
        member.startsWith('/') ||
        member.contains('..') ||
        (!member.startsWith('bundle/') && member != 'VERSION')) {
      throw StateError('Unexpected archive path: $member');
    }
  }
  if (!sawEntry) {
    throw StateError('Release archive is empty.');
  }
}

/// Resolves the enclosing `.app` bundle directory from a macOS executable path
/// such as `/Applications/Tasks.app/Contents/MacOS/Tasks`.
Directory? resolveRunningMacosAppBundle(String executablePath) {
  Directory current = File(executablePath).parent;
  while (true) {
    if (current.path.endsWith('.app')) {
      return current;
    }
    final Directory parent = current.parent;
    if (parent.path == current.path) {
      return null;
    }
    current = parent;
  }
}

String _shQuote(String raw) => "'${raw.replaceAll("'", "'\\''")}'";

/// Generates a self-deleting POSIX shell script that waits for [targetPid] to
/// exit, atomically swaps [targetAppPath] with [stageAppPath] (rolling back to
/// [previousAppPath] if replacement fails), clears any quarantine attribute,
/// and relaunches [targetAppPath] with `open -n`.
String buildMacosAtomicSwapScript({
  required int targetPid,
  required String targetAppPath,
  required String stageAppPath,
  required String previousAppPath,
}) {
  return '''#!/bin/sh
set -eu
TARGET_PID=$targetPid
TARGET_APP=${_shQuote(targetAppPath)}
STAGE_APP=${_shQuote(stageAppPath)}
PREV_APP=${_shQuote(previousAppPath)}

i=0
while kill -0 "\$TARGET_PID" 2>/dev/null && [ "\$i" -lt 100 ]; do
  sleep 0.15
  i=\$((i + 1))
done

if [ ! -d "\$STAGE_APP" ]; then
  rm -f "\$0"
  exit 1
fi

rm -rf "\$PREV_APP"
if [ -d "\$TARGET_APP" ]; then
  mv "\$TARGET_APP" "\$PREV_APP"
fi

if ! mv "\$STAGE_APP" "\$TARGET_APP"; then
  if [ -d "\$PREV_APP" ] && [ ! -e "\$TARGET_APP" ]; then
    mv "\$PREV_APP" "\$TARGET_APP" || true
  fi
  rm -f "\$0"
  exit 1
fi

rm -rf "\$PREV_APP"
xattr -dr com.apple.quarantine "\$TARGET_APP" 2>/dev/null || true
open -n "\$TARGET_APP" >/dev/null 2>&1 || true
rm -f "\$0"
''';
}

/// Copies legacy local app data out of a macOS App Sandbox container into the
/// standard non-sandbox `~/Library/Application Support/<subdir>` directory if
/// the destination is empty.
Future<bool> migrateMacosSandboxDirectory({
  required String homeDir,
  required String macosBundleId,
  required String appSupportSubdir,
}) async {
  final Directory sandboxDir = Directory(
    '$homeDir/Library/Containers/$macosBundleId/Data/Library/Application Support/$appSupportSubdir',
  );
  if (!await sandboxDir.exists()) {
    return false;
  }
  final List<FileSystemEntity> sandboxEntries =
      await sandboxDir.list().toList();
  if (sandboxEntries.isEmpty) {
    return false;
  }
  final Directory targetDir = Directory(
    '$homeDir/Library/Application Support/$appSupportSubdir',
  );
  final File marker = File('${targetDir.path}/.migrated-from-sandbox');
  if (await marker.exists()) {
    return false;
  }
  if (await targetDir.exists()) {
    final List<FileSystemEntity> existing = await targetDir.list().toList();
    if (existing.isNotEmpty) {
      return false;
    }
  }
  await targetDir.create(recursive: true);
  await _copyDirectoryRecursive(sandboxDir, targetDir);
  await marker.writeAsString('migrated-from:$macosBundleId\n');
  return true;
}

Future<void> _copyDirectoryRecursive(Directory source, Directory target) async {
  await for (final FileSystemEntity entity in source.list(followLinks: false)) {
    final String name = entity.uri.pathSegments
        .where((String s) => s.isNotEmpty)
        .last;
    final String destPath = '${target.path}/$name';
    if (entity is File) {
      await entity.copy(destPath);
    } else if (entity is Directory) {
      final Directory sub = Directory(destPath);
      await sub.create(recursive: true);
      await _copyDirectoryRecursive(entity, sub);
    }
  }
}

/// Streams a release archive over HTTPS with throttled byte progress, enforces
/// exact byte length, and verifies SHA-256 checksum before returning.
Future<void> downloadVerifiedDesktopRelease({
  required http.Client client,
  required Uri url,
  required File target,
  required String expectedSha256,
  required int expectedBytes,
  AsodyaDesktopUpdateProgressCallback? onProgress,
}) async {
  if (url.scheme != 'https') {
    throw StateError('Release downloads must use HTTPS.');
  }
  final http.StreamedResponse response = await client
      .send(http.Request('GET', url))
      .timeout(const Duration(minutes: 5));
  if (response.statusCode != 200) {
    throw StateError('Download failed with HTTP ${response.statusCode}.');
  }
  final int total = expectedBytes > 0
      ? expectedBytes
      : (response.contentLength ?? 0);
  int received = 0;
  DateTime lastReport = DateTime.fromMillisecondsSinceEpoch(0);
  onProgress?.call(
    AsodyaDesktopUpdateProgress(
      AsodyaDesktopUpdateStage.downloading,
      totalBytes: total > 0 ? total : null,
    ),
  );

  final IOSink sink = target.openWrite();
  try {
    await for (final List<int> chunk in response.stream.timeout(
      const Duration(minutes: 5),
    )) {
      sink.add(chunk);
      received += chunk.length;
      if (expectedBytes > 0 && received > expectedBytes) {
        throw StateError('Release archive exceeds its declared size.');
      }
      final DateTime now = DateTime.now();
      if (now.difference(lastReport).inMilliseconds >= 125 ||
          received == total) {
        lastReport = now;
        onProgress?.call(
          AsodyaDesktopUpdateProgress(
            AsodyaDesktopUpdateStage.downloading,
            receivedBytes: received,
            totalBytes: total > 0 ? total : null,
          ),
        );
      }
    }
    await sink.flush();
  } finally {
    await sink.close();
  }

  if (expectedBytes > 0 && received != expectedBytes) {
    throw StateError('Release archive is incomplete.');
  }
  onProgress?.call(
    AsodyaDesktopUpdateProgress(
      AsodyaDesktopUpdateStage.verifying,
      receivedBytes: received,
      totalBytes: total > 0 ? total : null,
    ),
  );
  final String digest = (await sha256.bind(target.openRead()).first)
      .toString()
      .toLowerCase();
  if (digest != expectedSha256.trim().toLowerCase()) {
    throw StateError('Downloaded archive SHA-256 verification failed.');
  }
}
