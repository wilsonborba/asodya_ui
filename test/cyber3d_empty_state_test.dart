import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AsodyaCyber3dCatalog', () {
    test('defines all 15 logical visual states with unique round-trip keys', () {
      expect(AsodyaVisualState.values.length, 15);
      final keys = <String>{};
      for (final state in AsodyaVisualState.values) {
        expect(state.key, isNotEmpty);
        expect(keys.add(state.key), isTrue);
        expect(AsodyaVisualState.fromKey(state.key), state);
      }
      expect(AsodyaVisualState.fromKey('unknown_state'), isNull);
    });

    test('defines all 10 cast members (5 humans + 5 robots/vehicles) and 5 poses', () {
      expect(AsodyaCastMember.values.length, 10);
      expect(
        AsodyaCastMember.values.where((m) => m.isHuman).length,
        5,
      );
      expect(
        AsodyaCastMember.values.where((m) => m.isRobotOrVehicle).length,
        5,
      );
      expect(AsodyaCastPose.values.length, 5);
      expect(AsodyaCyber3dCatalog.canonicalCastPoseTargetCount, 50);
    });

    test('resolves theme-paired sculptural 3D icons for Light, Dark Satin, and Dark Prism', () {
      final lightIcon = AsodyaCyber3dCatalog.resolveIcon(
        AsodyaVisualState.security,
        brightness: Brightness.light,
      );
      final darkSatinIcon = AsodyaCyber3dCatalog.resolveIcon(
        AsodyaVisualState.security,
        brightness: Brightness.dark,
      );
      final darkPrismIcon = AsodyaCyber3dCatalog.resolveIcon(
        AsodyaVisualState.security,
        brightness: Brightness.dark,
        preferPrismInDark: true,
      );

      expect(
        lightIcon.assetPath,
        'lib/presentation/assets/cyber_3d/icon_light_lock.webp',
      );
      expect(
        darkSatinIcon.assetPath,
        'lib/presentation/assets/cyber_3d/icon_dark_lock.webp',
      );
      expect(
        darkPrismIcon.assetPath,
        'lib/presentation/assets/cyber_3d/icon_prism_lock.webp',
      );
    });

    test('resolves all 50 cast x pose slots to staged assets under cyber_3d/', () {
      var dedicatedCount = 0;
      var fallbackCount = 0;

      for (final member in AsodyaCastMember.values) {
        for (final pose in AsodyaCastPose.values) {
          final ref = AsodyaCyber3dCatalog.resolveAvatar(
            member: member,
            pose: pose,
          );
          expect(
            ref.assetPath.startsWith('${AsodyaCyber3dCatalog.assetBaseDir}/'),
            isTrue,
          );
          expect(ref.assetPath.endsWith('.webp'), isTrue);
          expect(
            AsodyaCyber3dCatalog.stagedAvatarAssetPaths.contains(ref.assetPath),
            isTrue,
          );
          if (ref.hasDedicatedAsset) {
            dedicatedCount++;
          } else {
            fallbackCount++;
          }
        }
      }

      expect(dedicatedCount, AsodyaCyber3dCatalog.dedicatedCastPoseCount);
      expect(dedicatedCount, 16);
      expect(fallbackCount, 34);
      expect(dedicatedCount + fallbackCount, 50);
      expect(AsodyaCyber3dCatalog.stagedCastMembers.length, 7);
      expect(
        AsodyaCyber3dCatalog.pendingCastMembers,
        const [
          AsodyaCastMember.oldGuy,
          AsodyaCastMember.kid,
          AsodyaCastMember.miniCar,
        ],
      );
    });

    test('every staged asset exists on disk, loads via rootBundle, and obeys Rule 22', () async {
      expect(Directory('assets').existsSync(), isFalse);

      final assetDir = Directory(AsodyaCyber3dCatalog.assetBaseDir);
      expect(assetDir.existsSync(), isTrue);

      final diskWebpPaths = assetDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.webp'))
          .map((f) => f.path.replaceAll('\\', '/'))
          .toSet();

      expect(diskWebpPaths, AsodyaCyber3dCatalog.stagedAssetPaths);
      expect(AsodyaCyber3dCatalog.stagedIconAssetPaths.length, 15);
      expect(AsodyaCyber3dCatalog.stagedAvatarAssetPaths.length, 16);
      expect(AsodyaCyber3dCatalog.stagedAssetPaths.length, 31);

      for (final assetPath in AsodyaCyber3dCatalog.stagedAssetPaths) {
        final data = await rootBundle.load(assetPath);
        expect(data.lengthInBytes, greaterThan(1024));
      }
    });
  });

  group('AsodyaFloatingAvatar', () {
    testWidgets('renders transparent floating avatar with angled shadow and zero card border', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: AsodyaFloatingAvatar(
                castMember: AsodyaCastMember.blackGuy,
                pose: AsodyaCastPose.welcome,
                includePackage: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(AsodyaFloatingAvatar.avatarImageKey), findsOneWidget);
      expect(find.byKey(AsodyaFloatingAvatar.groundShadowKey), findsOneWidget);

      // Strict C3D4 rule: zero enclosing Card or bordered DecoratedBox inside avatar.
      expect(
        find.descendant(
          of: find.byType(AsodyaFloatingAvatar),
          matching: find.byType(Card),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(AsodyaFloatingAvatar),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
    });

    testWidgets('hides ground shadow when showGroundShadow is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AsodyaFloatingAvatar.forState(
              state: AsodyaVisualState.loading,
              showGroundShadow: false,
              includePackage: false,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(AsodyaFloatingAvatar.avatarImageKey), findsOneWidget);
      expect(find.byKey(AsodyaFloatingAvatar.groundShadowKey), findsNothing);
    });

    testWidgets('uses packages/asodya_ui/ asset key by default for consuming apps', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AsodyaFloatingAvatar(
              castMember: AsodyaCastMember.droid,
              pose: AsodyaCastPose.success,
            ),
          ),
        ),
      );
      await tester.pump();

      final image = tester.widget<Image>(
        find.byKey(AsodyaFloatingAvatar.avatarImageKey),
      );
      final assetImage = image.image as AssetImage;
      expect(assetImage.package, 'asodya_ui');
      expect(
        assetImage.keyName,
        'packages/asodya_ui/lib/presentation/assets/cyber_3d/avatar_droid_success.webp',
      );
    });
  });

  group('AsodyaEmptyState', () {
    testWidgets('uses 1 sculptural 3D icon for compact width (< 520px)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 380,
                child: AsodyaEmptyState(
                  state: AsodyaVisualState.emptyTasks,
                  title: 'No tasks yet',
                  body: 'Create your first task to start tracking progress.',
                  includePackage: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final imageFinder = find.byKey(AsodyaEmptyState.compactIconKey);
      expect(imageFinder, findsOneWidget);
      expect(find.byType(AsodyaFloatingAvatar), findsNothing);
      expect(find.byKey(AsodyaEmptyState.minimalVectorKey), findsNothing);

      final imageWidget = tester.widget<Image>(imageFinder);
      final assetImage = imageWidget.image as AssetImage;
      expect(
        assetImage.assetName,
        'lib/presentation/assets/cyber_3d/icon_light_note.webp',
      );
    });

    testWidgets('uses dark titanium or prism 3D icon in Dark Mode for compact width', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            extensions: const [
              AsodyaCyber3dTheme(preferPrismIconsInDark: true),
            ],
          ),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: AsodyaEmptyState(
                  state: AsodyaVisualState.analytics,
                  title: 'No analytics data',
                  includePackage: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final imageWidget = tester.widget<Image>(
        find.byKey(AsodyaEmptyState.compactIconKey),
      );
      final assetImage = imageWidget.image as AssetImage;
      expect(
        assetImage.assetName,
        'lib/presentation/assets/cyber_3d/icon_prism_chart.webp',
      );
    });

    testWidgets('uses transparent floating 3D avatar for medium-to-large width (>= 520px)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 680,
                child: AsodyaEmptyState(
                  state: AsodyaVisualState.emptySearch,
                  title: 'No matching results',
                  body: 'Try a shorter keyword or clear active filters.',
                  includePackage: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(AsodyaEmptyState.heroAvatarKey), findsOneWidget);
      expect(find.byType(AsodyaFloatingAvatar), findsOneWidget);
      expect(find.byKey(AsodyaFloatingAvatar.groundShadowKey), findsOneWidget);
      expect(find.byKey(AsodyaEmptyState.compactIconKey), findsNothing);
    });

    testWidgets('explicit AsodyaStateSize overrides container width breakpoint', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 800,
                child: AsodyaEmptyState(
                  state: AsodyaVisualState.welcome,
                  title: 'Compact override',
                  size: AsodyaStateSize.compact,
                  includePackage: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(AsodyaEmptyState.compactIconKey), findsOneWidget);
      expect(find.byType(AsodyaFloatingAvatar), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: AsodyaEmptyState(
                  state: AsodyaVisualState.welcome,
                  title: 'Hero override',
                  size: AsodyaStateSize.hero,
                  includePackage: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AsodyaFloatingAvatar), findsOneWidget);
      expect(find.byKey(AsodyaEmptyState.compactIconKey), findsNothing);
    });

    testWidgets('respects minimal3dMode via parameter and AsodyaCyber3dTheme', (tester) async {
      // Theme-driven minimal3dMode
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: const [AsodyaCyber3dTheme(minimal3dMode: true)],
          ),
          home: const Scaffold(
            body: SizedBox(
              width: 720,
              child: AsodyaEmptyState(
                state: AsodyaVisualState.error,
                title: 'Connection failed',
                body: 'Retry when the network is available.',
                includePackage: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(AsodyaEmptyState.minimalVectorKey), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(find.byType(AsodyaFloatingAvatar), findsNothing);

      // Parameter override (minimal3dMode: false beats theme true)
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: const [AsodyaCyber3dTheme(minimal3dMode: true)],
          ),
          home: const Scaffold(
            body: SizedBox(
              width: 720,
              child: AsodyaEmptyState(
                state: AsodyaVisualState.error,
                title: 'Connection failed',
                minimal3dMode: false,
                includePackage: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AsodyaFloatingAvatar), findsOneWidget);
      expect(find.byKey(AsodyaEmptyState.minimalVectorKey), findsNothing);

      // Custom fallbackIcon widget when minimal3dMode is true
      const customKey = ValueKey<String>('custom_fallback_icon');
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 720,
              child: AsodyaEmptyState(
                state: AsodyaVisualState.offline,
                title: 'Offline mode',
                minimal3dMode: true,
                fallbackIcon: Icon(Icons.wifi_off, key: customKey),
                includePackage: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(customKey), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('renders title, body, and triggers primary and secondary actions', (tester) async {
      var primaryTapped = false;
      var secondaryTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              child: AsodyaEmptyState(
                state: AsodyaVisualState.emptyProjects,
                title: 'No projects in this workspace',
                body: 'Start a new project or import an existing repository.',
                primaryActionLabel: 'Create project',
                onPrimaryAction: () => primaryTapped = true,
                secondaryActionLabel: 'Learn more',
                onSecondaryAction: () => secondaryTapped = true,
                includePackage: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('No projects in this workspace'), findsOneWidget);
      expect(
        find.text('Start a new project or import an existing repository.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Create project'));
      await tester.tap(find.text('Learn more'));
      await tester.pump();

      expect(primaryTapped, isTrue);
      expect(secondaryTapped, isTrue);
    });

    testWidgets('renders all 15 visual states cleanly in compact, hero, and minimal modes', (tester) async {
      for (final state in AsodyaVisualState.values) {
        for (final mode in [
          (size: AsodyaStateSize.compact, minimal: false),
          (size: AsodyaStateSize.hero, minimal: false),
          (size: AsodyaStateSize.hero, minimal: true),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: SizedBox(
                    width: mode.size == AsodyaStateSize.hero ? 700 : 380,
                    child: AsodyaEmptyState(
                      state: state,
                      title: 'State ${state.key}',
                      body: 'Verification copy.',
                      size: mode.size,
                      minimal3dMode: mode.minimal,
                      includePackage: false,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
