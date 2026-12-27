import 'dart:ui' as ui;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingImageProvider extends ImageProvider<_FailingImageProvider> {
  const _FailingImageProvider();

  @override
  Future<_FailingImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_FailingImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _FailingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(Exception('Simulated 404 avatar')),
    );
  }
}

class _SolidColorImageProvider extends ImageProvider<_SolidColorImageProvider> {
  const _SolidColorImageProvider();

  @override
  Future<_SolidColorImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_SolidColorImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _SolidColorImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(_createImageInfo());
  }

  Future<ImageInfo> _createImageInfo() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 8, 8),
      Paint()..color = AsodyaColors.brandPurpleDark,
    );
    final ui.Image image = await recorder.endRecording().toImage(8, 8);
    return ImageInfo(image: image);
  }
}

void main() {
  group('AsodyaUserAvatar', () {
    test('resolves shared avatar URI strictly to /user/avatar/v1/{uuid}', () {
      const AsodyaUserAvatar avatar = AsodyaUserAvatar(
        userUuidId: 'abc-123-def',
        displayName: 'Wilson Borba',
      );
      expect(
        avatar.resolvedAvatarUri.toString(),
        'https://api.asodya.com/user/avatar/v1/abc-123-def',
      );
      expect(
        avatar.resolvedAvatarUri.toString().contains('/apps/profile/'),
        isFalse,
      );

      const AsodyaUserAvatar relativeVersioned = AsodyaUserAvatar(
        userUuidId: 'abc-123-def',
        avatarUrl: '/user/avatar/v1/abc-123-def?v=77e7478b0afc47688c86fd9a09f89c37',
      );
      expect(
        relativeVersioned.resolvedAvatarUri.toString(),
        'https://api.asodya.com/user/avatar/v1/abc-123-def?v=77e7478b0afc47688c86fd9a09f89c37',
      );

      final AsodyaUserAvatar fromProfile = AsodyaUserAvatar.fromProfile(
        const AsodyaUserProfile(
          userUuidId: 'abc-123-def',
          avatarUrl: 'https://api.asodya.com/user/avatar/v1/abc-123-def?v=nextref',
        ),
      );
      expect(
        fromProfile.resolvedAvatarUri.toString(),
        'https://api.asodya.com/user/avatar/v1/abc-123-def?v=nextref',
      );
    });

    testWidgets(
      'guards empty userUuidId cleanly by rendering fallback instead of throwing',
      (WidgetTester tester) async {
        const AsodyaUserAvatar blankWithName = AsodyaUserAvatar(
          userUuidId: '   ',
          displayName: 'Wilson Borba',
          app: AsodyaAppId.asodya,
        );
        expect(blankWithName.resolvedAvatarUri, isNull);

        final List<Uri> openedUris = <Uri>[];
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Center(
                child: AsodyaUserAvatar(
                  userUuidId: '   ',
                  displayName: 'Wilson Borba',
                  app: AsodyaAppId.asodya,
                  onOpenUri: openedUris.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaUserAvatar.fallbackKey), findsOneWidget);
        expect(find.text('WB'), findsOneWidget);

        // Main hub Support link omits ?app=asodya consistently.
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaUserAvatar.menuSupportKey));
        await tester.pumpAndSettle();
        expect(openedUris.last.toString(), 'https://supports.asodya.com');

        // Empty userUuidId with no displayName or email falls back to icon.
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: const Scaffold(
              body: Center(
                child: AsodyaUserAvatar(userUuidId: ''),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaUserAvatar.fallbackKey), findsOneWidget);
        expect(find.byType(AsodyaIcon), findsOneWidget);
      },
    );

    testWidgets(
      'falls back cleanly to uppercase initials when avatar fetch fails',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: const Scaffold(
              body: Center(
                child: AsodyaUserAvatar(
                  userUuidId: 'user-404',
                  displayName: 'Wilson Borba',
                  imageProviderOverride: _FailingImageProvider(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaUserAvatar.fallbackKey), findsOneWidget);
        expect(find.text('WB'), findsOneWidget);
      },
    );

    testWidgets(
      'falls back to user workflow icon when name and email are absent',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: const Scaffold(
              body: Center(
                child: AsodyaUserAvatar(
                  userUuidId: 'user-anonymous',
                  imageProviderOverride: _FailingImageProvider(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaUserAvatar.fallbackKey), findsOneWidget);
        expect(find.byType(AsodyaIcon), findsOneWidget);
      },
    );

    testWidgets(
      'opens account menu with Profile, Support, Theme, Sign Out and gates Admin to accessLevel == 1',
      (WidgetTester tester) async {
        final List<Uri> openedUris = <Uri>[];
        bool toggledTheme = false;
        bool signedOut = false;

        Future<void> pumpAvatar(int accessLevel) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: AsodyaTheme.dark(),
              home: Scaffold(
                body: Center(
                  child: AsodyaUserAvatar(
                    userUuidId: 'user-77',
                    displayName: 'Wilson Borba',
                    email: 'wilson@example.com',
                    accessLevel: accessLevel,
                    app: AsodyaAppId.tasks,
                    imageProviderOverride: const _SolidColorImageProvider(),
                    onOpenUri: openedUris.add,
                    onToggleTheme: () => toggledTheme = true,
                    onSignOut: () => signedOut = true,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // Standard user (accessLevel == 0): Admin item must not exist.
        await pumpAvatar(0);
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaUserAvatar.menuProfileKey), findsOneWidget);
        expect(find.byKey(AsodyaUserAvatar.menuSupportKey), findsOneWidget);
        expect(find.byKey(AsodyaUserAvatar.menuAdminKey), findsNothing);
        expect(find.byKey(AsodyaUserAvatar.menuThemeKey), findsOneWidget);
        expect(find.byKey(AsodyaUserAvatar.menuSignOutKey), findsOneWidget);

        await tester.tap(find.byKey(AsodyaUserAvatar.menuSupportKey));
        await tester.pumpAndSettle();
        expect(
          openedUris.last.toString(),
          'https://supports.asodya.com?app=tasks',
        );

        // Open again and trigger Profile.
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaUserAvatar.menuProfileKey));
        await tester.pumpAndSettle();
        expect(openedUris.last.toString(), 'https://profile.asodya.com');

        // Open again and toggle theme.
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaUserAvatar.menuThemeKey));
        await tester.pumpAndSettle();
        expect(toggledTheme, isTrue);

        // Open again and sign out.
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaUserAvatar.menuSignOutKey));
        await tester.pumpAndSettle();
        expect(signedOut, isTrue);

        // Admin user (accessLevel == 1): Admin item appears and opens admin portal.
        await pumpAvatar(1);
        await tester.tap(find.byKey(AsodyaUserAvatar.buttonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaUserAvatar.menuAdminKey), findsOneWidget);
        await tester.tap(find.byKey(AsodyaUserAvatar.menuAdminKey));
        await tester.pumpAndSettle();
        expect(openedUris.last.toString(), 'https://admin.asodya.com');
      },
    );
  });

  group('AsodyaFooter', () {
    final DateTime deployedAt = DateTime.parse('2026-12-15T18:40:28+07:00');

    testWidgets(
      'renders canonical central links and Rule 29 single-line version label for sub-app',
      (WidgetTester tester) async {
        final List<Uri> openedUris = <Uri>[];
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: AsodyaFooter(
                  app: AsodyaAppId.tasks,
                  version: '0.3.0',
                  deployedAt: deployedAt,
                  onOpenUri: openedUris.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tasks'), findsOneWidget);
        expect(find.text('Asodya Tasks'), findsNothing);
        expect(
          find.text('v0.3.0 \u00B7 2026-12-15 18:40:28 ICT'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(AsodyaFooter.linkKey('privacy')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('terms')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('consent')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('status')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('support')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('about')));

        expect(
          openedUris.map((Uri u) => u.toString()).toList(),
          <String>[
            'https://asodya.com/privacy-policy',
            'https://asodya.com/terms-of-service',
            'https://asodya.com/consent',
            'https://asodya.com/status',
            'https://supports.asodya.com?app=tasks',
            'https://asodya.com/about',
          ],
        );
      },
    );

    testWidgets(
      'routes locally on main Asodya domain and stacks cleanly on mobile',
      (WidgetTester tester) async {
        final List<String> navigatedRoutes = <String>[];
        final List<Uri> openedUris = <Uri>[];
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: AsodyaFooter(
                  app: AsodyaAppId.asodya,
                  version: '1.2.0',
                  deployedAt: deployedAt,
                  onNavigateRoute: navigatedRoutes.add,
                  onOpenUri: openedUris.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Asodya'), findsOneWidget);
        await tester.tap(find.byKey(AsodyaFooter.linkKey('privacy')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('terms')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('consent')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('about')));
        await tester.tap(find.byKey(AsodyaFooter.linkKey('support')));

        expect(
          navigatedRoutes,
          <String>[
            '/privacy-policy',
            '/terms-of-service',
            '/consent',
            '/about',
          ],
        );
        expect(
          openedUris.map((Uri u) => u.toString()).toList(),
          <String>['https://supports.asodya.com'],
        );
      },
    );
  });
}
