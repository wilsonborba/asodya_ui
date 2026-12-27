import 'dart:ui' as ui;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAvatarImageProvider extends ImageProvider<_TestAvatarImageProvider> {
  const _TestAvatarImageProvider();

  @override
  Future<_TestAvatarImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_TestAvatarImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _TestAvatarImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(_buildImage());
  }

  Future<ImageInfo> _buildImage() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 8, 8),
      Paint()..color = AsodyaColors.brandCyanDark,
    );
    return ImageInfo(image: await recorder.endRecording().toImage(8, 8));
  }
}

void main() {
  final DateTime deployedAt = DateTime.parse('2026-12-26T15:30:00+07:00');

  group('AsodyaPublicShell', () {
    testWidgets(
      'desktop renders clean sub-app lockup, canonical tabs, Contact -> supports, Sign In, no-stretch container, and footer',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1600, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<String> routes = <String>[];
        final List<Uri> uris = <Uri>[];
        bool signedInClicked = false;
        bool themeToggled = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.tasks,
              version: '0.4.0',
              deployedAt: deployedAt,
              activeDestination: AsodyaPublicNavDestination.overview,
              showDownloads: true,
              subTabs: const <AsodyaPublicSubTab>[
                AsodyaPublicSubTab(
                  id: 'features',
                  label: 'Features',
                  route: '/overview/features',
                ),
                AsodyaPublicSubTab(
                  id: 'api',
                  label: 'API',
                  route: '/overview/api',
                ),
              ],
              activeSubTabId: 'features',
              onNavigateRoute: routes.add,
              onOpenUri: uris.add,
              onSignIn: () => signedInClicked = true,
              onToggleTheme: () => themeToggled = true,
              body: const SizedBox(
                height: 200,
                child: Text('Tasks overview body'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // AS3.CHROME.CONTROLS.01: desktop top bar displays separate theme toggle by default when onToggleTheme is set.
        expect(find.byKey(AsodyaPublicShell.themeToggleKey), findsOneWidget);
        await tester.tap(find.byKey(AsodyaPublicShell.themeToggleKey));
        expect(themeToggled, isTrue);

        // Brand lockup shows clean sub-app name without "Asodya " prefix and no Home tab.
        expect(find.text('Asodya Tasks'), findsNothing);
        expect(find.text('Home'), findsNothing);
        expect(find.byKey(AsodyaPublicShell.brandButtonKey), findsOneWidget);

        // Top bar tabs visible on desktop; mobile menu button hidden.
        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.overview),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.downloads),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.about),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.contact),
          ),
          findsOneWidget,
        );
        expect(find.byKey(AsodyaPublicShell.mobileMenuButtonKey), findsNothing);

        // Desktop body container enforces AS3.RULE.01 maxWidth (1200px on 1600px screen).
        final Size bodyBoxSize =
            tester.getSize(find.byKey(AsodyaPublicShell.bodyContainerKey));
        expect(bodyBoxSize.width, lessThanOrEqualTo(AsodyaSpacing.contentMaxWidth));

        // Tapping logo navigates to '/'.
        await tester.tap(find.byKey(AsodyaPublicShell.brandButtonKey));
        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.overview),
          ),
        );
        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.downloads),
          ),
        );
        await tester.tap(find.byKey(AsodyaPublicShell.subTabKey('api')));

        expect(
          routes,
          <String>['/', '/overview', '/downloads', '/overview/api'],
        );

        // Sub-app About redirects centrally; Contact goes straight to supports.asodya.com.
        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.about),
          ),
        );
        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.contact),
          ),
        );
        expect(
          uris.map((Uri u) => u.toString()).toList(),
          <String>[
            'https://asodya.com/about',
            'https://supports.asodya.com?app=tasks',
          ],
        );

        // Right controls: Sign In CTA present; optional theme toggle works when opted in.
        await tester.tap(find.byKey(AsodyaPublicShell.signInButtonKey));
        expect(signedInClicked, isTrue);

        // Mandatory footer with Rule 29 version label present.
        expect(find.byKey(AsodyaFooter.footerKey), findsOneWidget);
        expect(
          find.text('v0.4.0 \u00B7 2026-12-26 15:30:00 ICT'),
          findsOneWidget,
        );

        // Opting out of top-bar theme toggle hides it cleanly.
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.tasks,
              version: '0.4.0',
              deployedAt: deployedAt,
              showThemeToggleInTopBar: false,
              onSignIn: () {},
              onToggleTheme: () => themeToggled = true,
              body: const Text('Tasks overview body'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaPublicShell.themeToggleKey), findsNothing);
      },
    );

    testWidgets(
      'hides Downloads tab when showDownloads is false and shows AsodyaUserAvatar when authenticated',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.asodya,
              version: '1.0.0',
              deployedAt: deployedAt,
              showDownloads: false,
              showThemeToggleInTopBar: true,
              onToggleTheme: () {},
              user: const AsodyaUserProfile(
                userUuidId: 'user-99',
                displayName: 'Wilson Borba',
                accessLevel: 1,
              ),
              avatarImageProviderOverride: const _TestAvatarImageProvider(),
              body: const Text('Main hub'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.downloads),
          ),
          findsNothing,
        );
        expect(find.byKey(AsodyaPublicShell.signInButtonKey), findsNothing);
        // AS3.CHROME.CONTROLS.01: separate top-bar theme toggle stays visible alongside AsodyaUserAvatar.
        expect(find.byKey(AsodyaPublicShell.themeToggleKey), findsOneWidget);
        expect(find.byType(AsodyaUserAvatar), findsOneWidget);
      },
    );

    testWidgets(
      'main Asodya domain routes About locally and redirects Contact to supports.asodya.com',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<String> routes = <String>[];
        final List<Uri> uris = <Uri>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.asodya,
              version: '1.0.0',
              deployedAt: deployedAt,
              onNavigateRoute: routes.add,
              onOpenUri: uris.add,
              body: const Text('Asodya main hub'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.about),
          ),
        );
        await tester.tap(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.contact),
          ),
        );

        expect(routes, <String>['/about']);
        expect(
          uris.map((Uri u) => u.toString()).toList(),
          <String>['https://supports.asodya.com'],
        );
      },
    );

    testWidgets(
      'mobile opens slide drawer with explicit X close button and navigates cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<String> routes = <String>[];
        final List<Uri> uris = <Uri>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.cortex,
              version: '0.5.0',
              deployedAt: deployedAt,
              showDownloads: true,
              onNavigateRoute: routes.add,
              onOpenUri: uris.add,
              onToggleTheme: () {},
              onSignIn: () {},
              body: const Text('Cortex landing'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            AsodyaPublicShell.navItemKey(AsodyaPublicNavDestination.overview),
          ),
          findsNothing,
        );
        expect(
          find.byKey(AsodyaPublicShell.mobileMenuButtonKey),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(AsodyaPublicShell.mobileMenuButtonKey),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaPublicShell.mobileDrawerKey), findsOneWidget);
        expect(
          find.byKey(AsodyaPublicShell.drawerSignInButtonKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaPublicShell.mobileDrawerCloseKey),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(
            AsodyaPublicShell.drawerItemKey(AsodyaPublicNavDestination.contact),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          uris.map((Uri u) => u.toString()).toList(),
          <String>['https://supports.asodya.com?app=cortex'],
        );

        // Open drawer again and close explicitly via X button.
        await tester.tap(find.byKey(AsodyaPublicShell.mobileMenuButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaPublicShell.mobileDrawerCloseKey));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaPublicShell.mobileDrawerKey), findsNothing);
      },
    );

    testWidgets(
      'renders without horizontal overflow across 320x640, 390x844, 768x1024, and 1440x900 for tasks and certifications',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);

        const List<Size> viewports = <Size>[
          Size(320, 640),
          Size(390, 844),
          Size(768, 1024),
          Size(1440, 900),
        ];

        for (final AsodyaAppId app in const <AsodyaAppId>[
          AsodyaAppId.tasks,
          AsodyaAppId.certifications,
        ]) {
          for (final Size viewport in viewports) {
            tester.view.physicalSize = viewport;
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(
              MaterialApp(
                theme: viewport.width <= 390
                    ? AsodyaTheme.light()
                    : AsodyaTheme.dark(),
                home: AsodyaPublicShell(
                  app: app,
                  version: '0.3.0',
                  deployedAt: deployedAt,
                  showDownloads: true,
                  signInLabel: 'Open Workspace',
                  onSignIn: () {},
                  body: const Text('Shell responsive check'),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason: 'app=${app.name}, viewport=$viewport',
            );

            final Size brandSize = tester.getSize(
              find.byKey(AsodyaPublicShell.brandButtonKey),
            );
            expect(
              brandSize.height,
              greaterThanOrEqualTo(44.0),
              reason: 'brand touch target at $viewport',
            );

            if (viewport.width < AsodyaSpacing.desktopMinWidth) {
              final Size menuSize = tester.getSize(
                find.byKey(AsodyaPublicShell.mobileMenuButtonKey),
              );
              expect(
                menuSize.width,
                greaterThanOrEqualTo(44.0),
                reason: 'menu button width at $viewport',
              );
              expect(
                menuSize.height,
                greaterThanOrEqualTo(44.0),
                reason: 'menu button height at $viewport',
              );

              await tester.tap(
                find.byKey(AsodyaPublicShell.mobileMenuButtonKey),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: 'drawer open at app=${app.name}, viewport=$viewport',
              );

              final Size closeSize = tester.getSize(
                find.byKey(AsodyaPublicShell.mobileDrawerCloseKey),
              );
              expect(closeSize.width, greaterThanOrEqualTo(44.0));
              expect(closeSize.height, greaterThanOrEqualTo(44.0));

              await tester.tap(
                find.byKey(AsodyaPublicShell.mobileDrawerCloseKey),
              );
              await tester.pumpAndSettle();
            }
          }
        }
      },
    );
  });
}
