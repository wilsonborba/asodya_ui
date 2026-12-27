import 'dart:convert';
import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:asodya_ui/domain/services/asodya_desktop_updater_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AS3.DESKTOP.AUTOUPDATE.01 version & metadata parsing', () {
    test('compareAsodyaSemver handles v-prefix, patch, and build numbers', () {
      expect(compareAsodyaSemver('1.5.3', '1.5.2'), greaterThan(0));
      expect(compareAsodyaSemver('v2.17.3', '2.17.2'), greaterThan(0));
      expect(compareAsodyaSemver('1.5.3', '1.5.3'), equals(0));
      expect(compareAsodyaSemver('1.5.2', '1.5.3'), lessThan(0));
      expect(compareAsodyaSemver('1.5.3+12', '1.5.3+11'), greaterThan(0));
      expect(compareAsodyaSemver('2.0.0', '1.99.99'), greaterThan(0));
    });

    test('parses all 4 Asodya app metadata payload shapes cleanly', () {
      const String sha =
          '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

      // Tasks Option 2 envelope + relative /downloads/ path
      const AsodyaDesktopUpdateConfig tasksCfg = AsodyaDesktopUpdateConfig(
        appSlug: 'tasks',
        linuxExecutableName: 'tasks',
        macosBundleId: 'com.asodya.tasks',
        macosAppBundleName: 'Tasks.app',
      );
      final AsodyaDesktopRelease? tasksMac = parseAsodyaDesktopRelease(
        decoded: <String, dynamic>{
          'message': <String, dynamic>{'code': 'ok', 'text': 'ok'},
          'data': <String, dynamic>{
            'available': true,
            'version': '1.5.3',
            'filename': 'tasks-macos-universal.dmg',
            'size_bytes': 24729986,
            'sha256': sha,
            'download_path': '/downloads/macos/installer.dmg',
          },
        },
        platform: AsodyaDesktopPlatform.macos,
        config: tasksCfg,
      );
      expect(tasksMac, isNotNull);
      expect(
        tasksMac!.downloadUrl.toString(),
        'https://api.asodya.com/apps/tasks/v1/downloads/macos/installer.dmg',
      );

      // Certifications direct payload + full /apps/... download_url
      const AsodyaDesktopUpdateConfig certCfg = AsodyaDesktopUpdateConfig(
        appSlug: 'certifications',
        linuxExecutableName: 'certifications',
        macosBundleId: 'com.asodya.certifications',
        macosAppBundleName: 'Certifications.app',
      );
      final AsodyaDesktopRelease? certMac = parseAsodyaDesktopRelease(
        decoded: <String, dynamic>{
          'available': true,
          'version': '2.8.1',
          'filename': 'certifications-2.8.1-macos-universal-development.zip',
          'size_bytes': 23253292,
          'sha256': sha,
          'download_url': '/apps/certifications/v1/downloads/macos/development.zip',
        },
        platform: AsodyaDesktopPlatform.macos,
        config: certCfg,
      );
      expect(
        certMac!.downloadUrl.toString(),
        'https://api.asodya.com/apps/certifications/v1/downloads/macos/development.zip',
      );

      // Cortex Option 2 envelope + full /apps/... download_path without filename
      const AsodyaDesktopUpdateConfig cortexCfg = AsodyaDesktopUpdateConfig(
        appSlug: 'cortex',
        linuxExecutableName: 'cortex',
        macosBundleId: 'com.asodya.cortex',
        macosAppBundleName: 'Cortex.app',
      );
      final AsodyaDesktopRelease? cortexLinux = parseAsodyaDesktopRelease(
        decoded: <String, dynamic>{
          'data': <String, dynamic>{
            'available': true,
            'version': '2.13.1',
            'size_bytes': 23229790,
            'sha256': sha,
            'download_path': '/apps/cortex/v1/downloads/linux-x64/tar.gz',
          },
        },
        platform: AsodyaDesktopPlatform.linux,
        config: cortexCfg,
      );
      expect(
        cortexLinux!.downloadUrl.toString(),
        'https://api.asodya.com/apps/cortex/v1/downloads/linux-x64/tar.gz',
      );
      expect(cortexLinux.filename, 'tar.gz');
    });
  });

  group('AS3.DESKTOP.AUTOUPDATE.01 security & atomic install invariants', () {
    test('validateLinuxTarListing blocks symlinks and path traversal', () {
      expect(
        () => validateLinuxTarListing(
          'drwxr-xr-x 0/0 0 1970-01-01 00:00 bundle/\n'
          '-rwxr-xr-x 0/0 100 1970-01-01 00:00 bundle/tasks\n'
          '-rw-r--r-- 0/0 6 1970-01-01 00:00 VERSION\n',
        ),
        returnsNormally,
      );
      expect(
        () => validateLinuxTarListing(
          'lrwxrwxrwx 0/0 0 1970-01-01 00:00 bundle/evil -> /etc/passwd\n',
        ),
        throwsStateError,
      );
      expect(
        () => validateLinuxTarListing(
          '-rw-r--r-- 0/0 10 1970-01-01 00:00 ../outside\n',
        ),
        throwsStateError,
      );
      expect(
        () => validateLinuxTarListing(
          '-rw-r--r-- 0/0 10 1970-01-01 00:00 /etc/shadow\n',
        ),
        throwsStateError,
      );
    });

    test('downloadVerifiedDesktopRelease rejects SHA-256 mismatch', () async {
      final Directory tmp = await Directory.systemTemp.createTemp('upd-sha-');
      addTearDown(() => tmp.delete(recursive: true));
      final List<int> body = utf8.encode('hello release bytes');
      final MockClient mock = MockClient.streaming((
        http.BaseRequest req,
        http.ByteStream bodyStream,
      ) async {
        return http.StreamedResponse(Stream<List<int>>.value(body), 200);
      });
      await expectLater(
        downloadVerifiedDesktopRelease(
          client: mock,
          url: Uri.parse('https://api.asodya.com/apps/tasks/v1/downloads/linux-x64/tar.gz'),
          target: File('${tmp.path}/archive.tar.gz'),
          expectedSha256: 'a' * 64,
          expectedBytes: body.length,
        ),
        throwsStateError,
      );
    });

    test('performs full Linux atomic swap, launcher refresh, and restart', () async {
      if (!Platform.isLinux) {
        return;
      }
      final Directory sandboxHome = await Directory.systemTemp.createTemp(
        'asodya-linux-upd-test-',
      );
      addTearDown(() => sandboxHome.delete(recursive: true));

      // Build a real valid .tar.gz release archive in a staging folder.
      final Directory pkgSrc = Directory('${sandboxHome.path}/pkgsrc');
      await Directory('${pkgSrc.path}/bundle/data/flutter_assets')
          .create(recursive: true);
      final File newBin = File('${pkgSrc.path}/bundle/tasks');
      await newBin.writeAsString('#!/bin/sh\necho new-version\n');
      await File('${pkgSrc.path}/VERSION').writeAsString('1.5.4\n');
      final File tarFile = File('${sandboxHome.path}/release.tar.gz');
      final ProcessResult tarRes = await Process.run('tar', <String>[
        '-czf',
        tarFile.path,
        '-C',
        pkgSrc.path,
        'bundle',
        'VERSION',
      ]);
      expect(tarRes.exitCode, 0);
      final List<int> tarBytes = await tarFile.readAsBytes();
      final String tarSha = sha256.convert(tarBytes).toString();

      // Pre-seed an older installed bundle at ~/.local/share/tasks/current.
      final Directory oldCurrent = Directory(
        '${sandboxHome.path}/.local/share/tasks/current/bundle',
      );
      await oldCurrent.create(recursive: true);
      await File('${sandboxHome.path}/.local/share/tasks/current/VERSION')
          .writeAsString('1.5.3\n');

      String? launchedPath;
      int? exitCode;
      final List<AsodyaDesktopUpdateStage> stages =
          <AsodyaDesktopUpdateStage>[];

      final IoAsodyaDesktopUpdater updater = IoAsodyaDesktopUpdater(
        platformOverride: AsodyaDesktopPlatform.linux,
        environmentOverride: <String, String>{'HOME': sandboxHome.path},
        detachedStartCallback: (String exec, List<String> args) async {
          launchedPath = exec;
        },
        exitCallback: (int code) {
          exitCode = code;
        },
      );

      final MockClient mock = MockClient.streaming((
        http.BaseRequest req,
        http.ByteStream bodyStream,
      ) async {
        return http.StreamedResponse(Stream<List<int>>.value(tarBytes), 200);
      });

      const AsodyaDesktopUpdateConfig cfg = AsodyaDesktopUpdateConfig(
        appSlug: 'tasks',
        linuxExecutableName: 'tasks',
        macosBundleId: 'com.asodya.tasks',
        macosAppBundleName: 'Tasks.app',
      );
      final AsodyaDesktopInstallOutcome outcome = await updater
          .installAndRestart(
            config: cfg,
            release: AsodyaDesktopRelease(
              platform: AsodyaDesktopPlatform.linux,
              version: '1.5.4',
              filename: 'tasks-linux-x64.tar.gz',
              downloadUrl: Uri.parse(
                'https://api.asodya.com/apps/tasks/v1/downloads/linux-x64/tar.gz',
              ),
              sha256: tarSha,
              sizeBytes: tarBytes.length,
            ),
            onProgress: (AsodyaDesktopUpdateProgress p) => stages.add(p.stage),
            client: mock,
          );

      expect(outcome, AsodyaDesktopInstallOutcome.restarted);
      expect(exitCode, 0);
      expect(
        launchedPath,
        '${sandboxHome.path}/.local/share/tasks/current/bundle/tasks',
      );
      expect(
        (await File(
          '${sandboxHome.path}/.local/share/tasks/current/VERSION',
        ).readAsString()).trim(),
        '1.5.4',
      );
      expect(
        await File('${sandboxHome.path}/.local/bin/tasks').exists(),
        isTrue,
      );
      expect(
        stages,
        containsAll(<AsodyaDesktopUpdateStage>[
          AsodyaDesktopUpdateStage.downloading,
          AsodyaDesktopUpdateStage.verifying,
          AsodyaDesktopUpdateStage.extracting,
          AsodyaDesktopUpdateStage.installing,
          AsodyaDesktopUpdateStage.restarting,
        ]),
      );
    });

    test('resolves macOS .app bundle, generates safe atomic swap script, and migrates sandbox data', () async {
      final Directory? resolved = resolveRunningMacosAppBundle(
        '/Applications/Tasks.app/Contents/MacOS/Tasks',
      );
      expect(resolved?.path, '/Applications/Tasks.app');
      expect(resolveRunningMacosAppBundle('/usr/local/bin/tasks'), isNull);

      final String script = buildMacosAtomicSwapScript(
        targetPid: 4242,
        targetAppPath: "/Applications/Wilson's Tasks.app",
        stageAppPath: "/Applications/.Tasks.app.stage.4242",
        previousAppPath: "/Applications/.Tasks.app.previous.4242",
      );
      expect(script, contains('TARGET_PID=4242'));
      expect(script, contains("'\\''"));
      expect(script, contains('xattr -dr com.apple.quarantine'));
      expect(script, contains('open -n "\$TARGET_APP"'));
      expect(script, contains('mv "\$PREV_APP" "\$TARGET_APP"'));

      // Verify macOS sandbox container migration helper copies once and never overwrites.
      final Directory fakeHome = await Directory.systemTemp.createTemp(
        'asodya-sandbox-mig-',
      );
      addTearDown(() => fakeHome.delete(recursive: true));
      final Directory legacyDir = Directory(
        '${fakeHome.path}/Library/Containers/com.asodya.annotations/Data/Library/Application Support/annotations',
      );
      await legacyDir.create(recursive: true);
      await File('${legacyDir.path}/notes.db').writeAsString('my-notes-v1');

      final bool migratedFirst = await migrateMacosSandboxDirectory(
        homeDir: fakeHome.path,
        macosBundleId: 'com.asodya.annotations',
        appSupportSubdir: 'annotations',
      );
      expect(migratedFirst, isTrue);
      expect(
        await File(
          '${fakeHome.path}/Library/Application Support/annotations/notes.db',
        ).readAsString(),
        'my-notes-v1',
      );

      // Second call must be a no-op (marker exists, never overwrites newer data).
      await File(
        '${fakeHome.path}/Library/Application Support/annotations/notes.db',
      ).writeAsString('my-notes-v2');
      final bool migratedSecond = await migrateMacosSandboxDirectory(
        homeDir: fakeHome.path,
        macosBundleId: 'com.asodya.annotations',
        appSupportSubdir: 'annotations',
      );
      expect(migratedSecond, isFalse);
      expect(
        await File(
          '${fakeHome.path}/Library/Application Support/annotations/notes.db',
        ).readAsString(),
        'my-notes-v2',
      );
    });
  });
}
