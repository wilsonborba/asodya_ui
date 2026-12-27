import 'dart:convert';
import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaIcons catalog and SVG path parser', () {
    test('provides at least 64 distinct compiled Spectrum 2 icons', () {
      expect(AsodyaIcons.all.length, greaterThanOrEqualTo(64));
      final Set<String> uniqueNames =
          AsodyaIcons.all.map((AsodyaIconData icon) => icon.name).toSet();
      expect(uniqueNames.length, AsodyaIcons.all.length);
    });

    test('includes all 65 required core icon constants', () {
      final Map<String, AsodyaIconData> requiredCore = <String, AsodyaIconData>{
        'home': AsodyaIcons.home,
        'dashboard': AsodyaIcons.dashboard,
        'menu': AsodyaIcons.menu,
        'close': AsodyaIcons.close,
        'search': AsodyaIcons.search,
        'filter': AsodyaIcons.filter,
        'sort': AsodyaIcons.sort,
        'add': AsodyaIcons.add,
        'edit': AsodyaIcons.edit,
        'delete': AsodyaIcons.delete,
        'check': AsodyaIcons.check,
        'checkCircle': AsodyaIcons.checkCircle,
        'clock': AsodyaIcons.clock,
        'calendar': AsodyaIcons.calendar,
        'folder': AsodyaIcons.folder,
        'document': AsodyaIcons.document,
        'note': AsodyaIcons.note,
        'shield': AsodyaIcons.shield,
        'lock': AsodyaIcons.lock,
        'unlock': AsodyaIcons.unlock,
        'user': AsodyaIcons.user,
        'users': AsodyaIcons.users,
        'settings': AsodyaIcons.settings,
        'support': AsodyaIcons.support,
        'chat': AsodyaIcons.chat,
        'bell': AsodyaIcons.bell,
        'star': AsodyaIcons.star,
        'flag': AsodyaIcons.flag,
        'target': AsodyaIcons.target,
        'chartBar': AsodyaIcons.chartBar,
        'chartLine': AsodyaIcons.chartLine,
        'layers': AsodyaIcons.layers,
        'code': AsodyaIcons.code,
        'terminal': AsodyaIcons.terminal,
        'spark': AsodyaIcons.spark,
        'cloud': AsodyaIcons.cloud,
        'download': AsodyaIcons.download,
        'upload': AsodyaIcons.upload,
        'share': AsodyaIcons.share,
        'link': AsodyaIcons.link,
        'externalLink': AsodyaIcons.externalLink,
        'copy': AsodyaIcons.copy,
        'refresh': AsodyaIcons.refresh,
        'arrowLeft': AsodyaIcons.arrowLeft,
        'arrowRight': AsodyaIcons.arrowRight,
        'chevronDown': AsodyaIcons.chevronDown,
        'chevronRight': AsodyaIcons.chevronRight,
        'chevronLeft': AsodyaIcons.chevronLeft,
        'info': AsodyaIcons.info,
        'warning': AsodyaIcons.warning,
        'error': AsodyaIcons.error,
        'success': AsodyaIcons.success,
        'eye': AsodyaIcons.eye,
        'eyeOff': AsodyaIcons.eyeOff,
        'sun': AsodyaIcons.sun,
        'moon': AsodyaIcons.moon,
        'globe': AsodyaIcons.globe,
        'inbox': AsodyaIcons.inbox,
        'tag': AsodyaIcons.tag,
        'pin': AsodyaIcons.pin,
        'kanban': AsodyaIcons.kanban,
        'list': AsodyaIcons.list,
        'grid': AsodyaIcons.grid,
        'logout': AsodyaIcons.logout,
        'login': AsodyaIcons.login,
      };

      expect(requiredCore.length, 65);
      for (final MapEntry<String, AsodyaIconData> entry
          in requiredCore.entries) {
        expect(AsodyaIcons.byKey[entry.key], same(entry.value));
        expect(entry.value.paths, isNotEmpty);
      }
    });

    test('parses and caches valid non-empty Path bounds for every icon', () {
      for (final AsodyaIconData icon in AsodyaIcons.all) {
        final List<Path> parsed = icon.parsedPaths;
        expect(parsed, isNotEmpty, reason: '${icon.name} has no parsed paths');
        expect(icon.parsedPaths, same(parsed),
            reason: 'paths should be cached');

        Rect combined = parsed.first.getBounds();
        for (final Path path in parsed.skip(1)) {
          combined = combined.expandToInclude(path.getBounds());
        }
        expect(combined.width, greaterThan(0), reason: icon.name);
        expect(combined.height, greaterThan(0), reason: icon.name);
        expect(combined.left, greaterThanOrEqualTo(-1.0), reason: icon.name);
        expect(combined.top, greaterThanOrEqualTo(-1.0), reason: icon.name);
        expect(combined.right, lessThanOrEqualTo(21.0), reason: icon.name);
        expect(combined.bottom, lessThanOrEqualTo(21.0), reason: icon.name);
      }
    });

    test(
        'parseAsodyaSvgPath handles quadratic/smooth curves and rejects bad data',
        () {
      final Path path = parseAsodyaSvgPath('M2,2 Q10,0 18,2 T18,18 L2,18 Z');
      final Rect bounds = path.getBounds();
      expect(bounds.width, greaterThan(10));
      expect(bounds.height, greaterThan(10));

      expect(() => parseAsodyaSvgPath(''), throwsFormatException);
      expect(() => parseAsodyaSvgPath('10 20'), throwsFormatException);
      expect(() => parseAsodyaSvgPath('M0,0 A5,5 0 0,0 10,10'),
          throwsFormatException);
      expect(() => parseAsodyaSvgPath('M0,0 Z 5'), throwsFormatException);
    });
  });

  group('AsodyaIcon widget', () {
    testWidgets('renders cleanly at 16px, 20px, and 24px', (
      WidgetTester tester,
    ) async {
      for (final double side in <double>[16, 20, 24]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AsodyaIcon(
                AsodyaIcons.home,
                size: side,
                color: const Color(0xFF8C52FF),
              ),
            ),
          ),
        );

        final Size renderedSize = tester.getSize(find.byType(AsodyaIcon));
        expect(renderedSize, Size.square(side));
        expect(find.byType(CustomPaint), findsOneWidget);
      }
    });

    testWidgets('inherits IconTheme size and color when not explicitly set', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: IconTheme(
            data: IconThemeData(
              size: 24,
              color: Color(0xFF22D3EE),
              opacity: 0.5,
            ),
            child: Center(
              child: AsodyaIcon(AsodyaIcons.shield),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(AsodyaIcon)), const Size.square(24));
      expect(find.byType(ExcludeSemantics), findsOneWidget);
    });

    testWidgets('exposes Semantics label only when semanticLabel is provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AsodyaIcon(
              AsodyaIcons.bell,
              semanticLabel: 'Notifications',
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    });

    testWidgets('pumps every icon in AsodyaIcons.all without error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: <Widget>[
              for (final AsodyaIconData icon in AsodyaIcons.all)
                AsodyaIcon(icon, size: 20, color: const Color(0xFF0F172A)),
            ],
          ),
        ),
      );

      expect(find.byType(AsodyaIcon), findsNWidgets(AsodyaIcons.all.length));
    });

    testWidgets('repaints only when icon or resolved color changes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AsodyaIcon(
              AsodyaIcons.home,
              size: 20,
              color: Color(0xFF8C52FF),
            ),
          ),
        ),
      );
      final CustomPainter firstPainter =
          tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AsodyaIcon(
              AsodyaIcons.home,
              size: 20,
              color: Color(0xFF8C52FF),
            ),
          ),
        ),
      );
      final CustomPainter samePainter =
          tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;
      expect(samePainter.shouldRepaint(firstPainter), isFalse);

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AsodyaIcon(
              AsodyaIcons.search,
              size: 20,
              color: Color(0xFF65E800),
            ),
          ),
        ),
      );
      final CustomPainter updatedPainter =
          tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;
      expect(updatedPainter.shouldRepaint(firstPainter), isTrue);
    });
  });

  group('AsodyaAppId registry', () {
    const List<AsodyaAppId> mainLogoApps = <AsodyaAppId>[
      AsodyaAppId.asodya,
      AsodyaAppId.supports,
      AsodyaAppId.profile,
      AsodyaAppId.admin,
    ];

    const List<AsodyaAppId> subApps = <AsodyaAppId>[
      AsodyaAppId.tasks,
      AsodyaAppId.annotations,
      AsodyaAppId.certifications,
      AsodyaAppId.cortex,
      AsodyaAppId.reports,
      AsodyaAppId.parallax,
      AsodyaAppId.oryzelo,
    ];

    test('contains all 11 canonical apps with unique slugs and subdomains', () {
      expect(AsodyaAppId.values.length, 11);
      expect(
        AsodyaAppId.values.map((AsodyaAppId a) => a.slug).toSet().length,
        11,
      );
      expect(
        AsodyaAppId.values.map((AsodyaAppId a) => a.subdomain).toSet().length,
        11,
      );
    });

    test('sub-app display names never carry an Asodya prefix', () {
      expect(AsodyaAppId.asodya.displayName, 'Asodya');
      for (final AsodyaAppId app in AsodyaAppId.values) {
        if (app == AsodyaAppId.asodya) {
          continue;
        }
        expect(
          app.displayName.toLowerCase().contains('asodya'),
          isFalse,
          reason: '${app.slug} displayName must not include Asodya prefix',
        );
      }
      expect(AsodyaAppId.tasks.displayName, 'Tasks');
      expect(AsodyaAppId.annotations.displayName, 'Annotations');
      expect(AsodyaAppId.certifications.displayName, 'Certifications');
      expect(AsodyaAppId.cortex.displayName, 'Cortex');
      expect(AsodyaAppId.reports.displayName, 'Reports');
      expect(AsodyaAppId.parallax.displayName, 'Parallax');
      expect(AsodyaAppId.oryzelo.displayName, 'Oryzelo');
      expect(AsodyaAppId.supports.displayName, 'Support');
      expect(AsodyaAppId.profile.displayName, 'Profile');
      expect(AsodyaAppId.admin.displayName, 'Admin');
    });

    test('resolves canonical subdomains and HTTPS URLs', () {
      expect(AsodyaAppId.asodya.subdomain, 'asodya.com');
      expect(AsodyaAppId.asodya.baseUrl, 'https://asodya.com');
      expect(AsodyaAppId.oryzelo.subdomain, 'oryzelo.asodya.com');
      expect(AsodyaAppId.supports.subdomain, 'supports.asodya.com');
      expect(AsodyaAppId.profile.subdomain, 'profile.asodya.com');
      expect(AsodyaAppId.admin.subdomain, 'admin.asodya.com');
      expect(AsodyaAppId.tasks.subdomain, 'tasks.asodya.com');
      expect(AsodyaAppId.annotations.subdomain, 'annotations.asodya.com');
      expect(AsodyaAppId.certifications.subdomain, 'certifications.asodya.com');
      expect(AsodyaAppId.cortex.subdomain, 'cortex.asodya.com');
      expect(AsodyaAppId.reports.subdomain, 'reports.asodya.com');
      expect(AsodyaAppId.parallax.subdomain, 'parallax.asodya.com');
      expect(AsodyaAppId.fromSlug('ORYZELO'), AsodyaAppId.oryzelo);
      expect(AsodyaAppId.fromSlug('unknown'), isNull);
    });

    test(
        'strictly maps main portals to asodya_logo.png and sub-apps to locked assets',
        () {
      for (final AsodyaAppId app in mainLogoApps) {
        expect(app.usesMainAsodyaLogo, isTrue);
        expect(app.hasSvgLogo, isFalse);
        expect(app.svgAssetPath, isNull);
        expect(app.primaryAssetPath, AsodyaAppId.mainLogoAsset);
        for (final AsodyaLogoPngSize size in AsodyaLogoPngSize.values) {
          expect(app.pngAssetPath(size), AsodyaAppId.mainLogoAsset);
        }
      }

      for (final AsodyaAppId app in subApps) {
        expect(app.usesMainAsodyaLogo, isFalse);
        expect(app.hasSvgLogo, isTrue);
        expect(
          app.svgAssetPath,
          'lib/presentation/assets/logos/${app.slug}.svg',
        );
        expect(
          app.pngAssetPath(AsodyaLogoPngSize.px48),
          'lib/presentation/assets/logos/${app.slug}_48.png',
        );
        expect(
          app.pngAssetPath(AsodyaLogoPngSize.px128),
          'lib/presentation/assets/logos/${app.slug}_128.png',
        );
        expect(
          app.pngAssetPath(AsodyaLogoPngSize.px512),
          'lib/presentation/assets/logos/${app.slug}_512.png',
        );
      }

      expect(AsodyaLogoPngSize.forLogicalSize(24), AsodyaLogoPngSize.px48);
      expect(AsodyaLogoPngSize.forLogicalSize(48), AsodyaLogoPngSize.px128);
      expect(AsodyaLogoPngSize.forLogicalSize(128), AsodyaLogoPngSize.px512);
    });
  });

  group('AsodyaLogo widget and Rule 22 asset integrity', () {
    test(
        'all 29 locked logo files and Apache-2.0 license archive exist on disk',
        () {
      expect(Directory('assets').existsSync(), isFalse);
      expect(Directory('tools').existsSync(), isFalse);

      final File licenseFile = File(
        'LICENSES/ADOBE_SPECTRUM_WORKFLOW_ICONS_APACHE_2.0.txt',
      );
      expect(licenseFile.existsSync(), isTrue);
      final String licenseText = licenseFile.readAsStringSync();
      expect(licenseText, contains('Apache License'));
      expect(licenseText, contains('Version 2.0'));
      expect(licenseText, contains('@adobe/spectrum-css-workflow-icons 5.0.0'));
      expect(licenseText, contains('Copyright 2015-2024 Adobe'));

      expect(File(AsodyaAppId.mainLogoAsset).existsSync(), isTrue);
      int assetCount = 1;
      for (final AsodyaAppId app in AsodyaAppId.values) {
        if (app.usesMainAsodyaLogo) {
          continue;
        }
        expect(File(app.svgAssetPath!).existsSync(), isTrue);
        assetCount++;
        for (final AsodyaLogoPngSize pngSize in AsodyaLogoPngSize.values) {
          expect(File(app.pngAssetPath(pngSize)).existsSync(), isTrue);
          assetCount++;
        }
      }
      expect(assetCount, 29);
    });

    testWidgets(
        'renders exact original asodya_logo.png for main portals even when svg requested',
        (
      WidgetTester tester,
    ) async {
      for (final AsodyaAppId app in <AsodyaAppId>[
        AsodyaAppId.asodya,
        AsodyaAppId.supports,
        AsodyaAppId.profile,
        AsodyaAppId.admin,
      ]) {
        const AsodyaLogoFormat requested = AsodyaLogoFormat.svg;
        final AsodyaLogo logo = AsodyaLogo(app, size: 40, format: requested);
        expect(logo.resolvesToSvg, isFalse);
        expect(logo.resolvedAssetPath, AsodyaAppId.mainLogoAsset);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: logo),
          ),
        );

        final Image image = tester.widget<Image>(find.byType(Image));
        final AssetImage provider = image.image as AssetImage;
        expect(provider.assetName, AsodyaAppId.mainLogoAsset);
        expect(provider.package, AsodyaAppId.packageName);
        expect(tester.getSize(find.byType(AsodyaLogo)), const Size.square(40));
      }
    });

    testWidgets('renders locked SVG and sized PNG assets for all 7 sub-apps', (
      WidgetTester tester,
    ) async {
      const List<AsodyaAppId> subApps = <AsodyaAppId>[
        AsodyaAppId.tasks,
        AsodyaAppId.annotations,
        AsodyaAppId.certifications,
        AsodyaAppId.cortex,
        AsodyaAppId.reports,
        AsodyaAppId.parallax,
        AsodyaAppId.oryzelo,
      ];

      for (final AsodyaAppId app in subApps) {
        final String svgSource = File(app.svgAssetPath!).readAsStringSync();
        expect(
          app.hasEmbeddedSvgText,
          isFalse,
          reason: '${app.slug} L1 SVG must be pure vector without <text>',
        );
        expect(
          svgSource.toLowerCase().contains('<text'),
          isFalse,
          reason: '${app.slug} L1 SVG must not contain <text> markup',
        );
        expect(
          svgSource.toUpperCase().contains('#FF7A00'),
          isFalse,
          reason: '${app.slug} locked SVG must not contain orange brand color',
        );

        final AsodyaLogo autoLogo = AsodyaLogo(app, size: 48);
        expect(autoLogo.resolvesToSvg, isTrue);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: autoLogo),
          ),
        );
        await tester.pump();
        expect(find.byType(SvgPicture), findsOneWidget);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AsodyaLogo(
                app,
                size: 48,
                format: AsodyaLogoFormat.svg,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(tester.getSize(find.byType(AsodyaLogo)), const Size.square(48));

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AsodyaLogo(
                app,
                size: 24,
                format: AsodyaLogoFormat.png,
              ),
            ),
          ),
        );
        final Image smallImage = tester.widget<Image>(find.byType(Image));
        final AssetImage smallProvider = smallImage.image as AssetImage;
        expect(
          smallProvider.assetName,
          'lib/presentation/assets/logos/${app.slug}_48.png',
        );
        expect(smallProvider.package, AsodyaAppId.packageName);
        expect(tester.getSize(find.byType(AsodyaLogo)), const Size.square(24));

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AsodyaLogo(
                app,
                size: 120,
                pngSize: AsodyaLogoPngSize.px512,
              ),
            ),
          ),
        );
        final Image largeImage = tester.widget<Image>(find.byType(Image));
        final AssetImage largeProvider = largeImage.image as AssetImage;
        expect(
          largeProvider.assetName,
          'lib/presentation/assets/logos/${app.slug}_512.png',
        );
        expect(largeProvider.package, AsodyaAppId.packageName);
      }
    });

    testWidgets('bundles all 29 locked logo assets under package asodya_ui', (
      WidgetTester tester,
    ) async {
      final List<String> expectedAssetPaths = <String>[
        AsodyaAppId.mainLogoAsset,
        for (final AsodyaAppId app in AsodyaAppId.values)
          if (!app.usesMainAsodyaLogo) ...<String>[
            app.svgAssetPath!,
            for (final AsodyaLogoPngSize pngSize in AsodyaLogoPngSize.values)
              app.pngAssetPath(pngSize),
          ],
      ];

      expect(expectedAssetPaths.length, 29);
      for (final String assetPath in expectedAssetPaths) {
        final ByteData bytes = await rootBundle.load(
          'packages/${AsodyaAppId.packageName}/$assetPath',
        );
        expect(bytes.lengthInBytes, greaterThan(0), reason: assetPath);
      }
    });

    test(
        'logo_registry.json lists 36 unique glyphs and deterministic generator --check passes',
        () {
      final File registryFile = File(
        '${AsodyaAppId.assetDirectory}/logo_registry.json',
      );
      expect(registryFile.existsSync(), isTrue);
      final Map<String, dynamic> registry =
          jsonDecode(registryFile.readAsStringSync()) as Map<String, dynamic>;
      expect(registry['standard'], 'AS3.LOGO.DETERMINISTIC.v2');
      expect(registry['total_glyphs'], 36);
      expect(registry['assigned_count'], 7);
      expect(registry['available_count'], 29);

      final List<dynamic> assignedApps =
          registry['assigned_apps'] as List<dynamic>;
      final List<dynamic> availableGlyphs =
          registry['available_glyphs'] as List<dynamic>;
      final Set<String> allGlyphIds = <String>{
        for (final dynamic item in assignedApps)
          (item as Map<String, dynamic>)['glyph_id'] as String,
        for (final dynamic item in availableGlyphs)
          (item as Map<String, dynamic>)['glyph_id'] as String,
      };
      expect(allGlyphIds.length, 36);
      expect(assignedApps.length, 7);

      final ProcessResult checkResult = Process.runSync(
        'python3',
        <String>['scripts/generate_subapp_logos.py', '--check'],
      );
      expect(
        checkResult.exitCode,
        0,
        reason: 'stderr=${checkResult.stderr}\nstdout=${checkResult.stdout}',
      );
    });
  });
}
