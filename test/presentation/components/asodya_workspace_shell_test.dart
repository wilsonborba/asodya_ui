import 'dart:ui' as ui;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestWorkspaceAvatarProvider
    extends ImageProvider<_TestWorkspaceAvatarProvider> {
  const _TestWorkspaceAvatarProvider();

  @override
  Future<_TestWorkspaceAvatarProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<_TestWorkspaceAvatarProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _TestWorkspaceAvatarProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(_buildImage());
  }

  Future<ImageInfo> _buildImage() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 8, 8),
      Paint()..color = AsodyaColors.brandGreenDark,
    );
    return ImageInfo(image: await recorder.endRecording().toImage(8, 8));
  }
}

void main() {
  final DateTime deployedAt = DateTime.parse('2026-12-26T18:00:00+07:00');

  const List<AsodyaWorkspaceNavItem> sampleItems = <AsodyaWorkspaceNavItem>[
    AsodyaWorkspaceNavItem(
      id: 'inbox',
      label: 'Inbox',
      icon: AsodyaIcons.inbox,
      route: '/inbox',
      badgeLabel: '4',
    ),
    AsodyaWorkspaceNavItem(
      id: 'board',
      label: 'Board',
      icon: AsodyaIcons.kanban,
      route: '/board',
    ),
    AsodyaWorkspaceNavItem(
      id: 'calendar',
      label: 'Calendar',
      icon: AsodyaIcons.calendar,
      route: '/calendar',
    ),
  ];

  group('AsodyaWorkspaceShell', () {
    testWidgets(
      'desktop renders collapsible left sidebar, ecosystem shortcuts, Admin gate (accessLevel == 1), secondary pane, and Rule 29 version',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<Uri> openedUris = <Uri>[];
        final List<String> selectedIds = <String>[];

        Future<void> pumpDesktop({required int accessLevel}) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: AsodyaTheme.dark(),
              home: AsodyaWorkspaceShell(
                app: AsodyaAppId.annotations,
                items: sampleItems,
                activeItemId: 'inbox',
                version: '0.8.1',
                deployedAt: deployedAt,
                user: AsodyaUserProfile(
                  userUuidId: 'user-55',
                  displayName: 'Wilson Borba',
                  accessLevel: accessLevel,
                ),
                avatarImageProviderOverride:
                    const _TestWorkspaceAvatarProvider(),
                secondaryPane: const Center(child: Text('Inspector context')),
                onSelectItem: (AsodyaWorkspaceNavItem item) =>
                    selectedIds.add(item.id),
                onOpenUri: openedUris.add,
                onToggleTheme: () {},
                body: const Center(child: Text('Workspace content')),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // Standard user: Account shortcuts live inside the bottom-left expandable sidebar account panel.
        await pumpDesktop(accessLevel: 0);
        expect(find.byKey(AsodyaWorkspaceShell.sidebarKey), findsOneWidget);
        expect(
          tester.getSize(find.byKey(AsodyaWorkspaceShell.sidebarKey)).width,
          AsodyaWorkspaceShell.expandedSidebarWidth,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountTriggerKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountPanelKey),
          findsNothing,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.secondaryPaneKey),
          findsOneWidget,
        );
        expect(
          find.text('v0.8.1 \u00B7 2026-12-26 18:00:00 ICT'),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountTriggerKey),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountPanelKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.profileShortcutKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.supportShortcutKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.adminShortcutKey),
          findsNothing,
        );

        // Tap nav item and ecosystem shortcuts.
        await tester.tap(find.byKey(AsodyaWorkspaceShell.navItemKey('board')));
        await tester.tap(find.byKey(AsodyaWorkspaceShell.profileShortcutKey));
        await tester.tap(find.byKey(AsodyaWorkspaceShell.supportShortcutKey));
        expect(selectedIds, <String>['board']);
        expect(
          openedUris.map((Uri u) => u.toString()).toList(),
          <String>[
            'https://profile.asodya.com',
            'https://supports.asodya.com?app=annotations',
          ],
        );

        // Collapse sidebar, then tapping collapsed account avatar expands sidebar + panel.
        await tester.tap(find.byKey(AsodyaWorkspaceShell.sidebarToggleKey));
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byKey(AsodyaWorkspaceShell.sidebarKey)).width,
          AsodyaWorkspaceShell.collapsedRailWidth,
        );
        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountTriggerKey),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byKey(AsodyaWorkspaceShell.sidebarKey)).width,
          AsodyaWorkspaceShell.expandedSidebarWidth,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountPanelKey),
          findsOneWidget,
        );

        // Admin user (accessLevel == 1): Admin shortcut visible and navigates to admin.asodya.com.
        await pumpDesktop(accessLevel: 1);
        expect(
          find.byKey(AsodyaWorkspaceShell.adminShortcutKey),
          findsOneWidget,
        );
        await tester.tap(find.byKey(AsodyaWorkspaceShell.adminShortcutKey));
        expect(openedUris.last.toString(), 'https://admin.asodya.com');
      },
    );

    testWidgets(
      'tablet Option A omits left rail, uses 56px 2-element top bar, and opens 300px right endDrawer',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(768, 1024);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: AsodyaWorkspaceShell(
              app: AsodyaAppId.supports,
              items: sampleItems,
              activeItemId: 'inbox',
              version: '0.1.0',
              deployedAt: deployedAt,
              user: const AsodyaUserProfile(
                userUuidId: 'user-88',
                displayName: 'Wilson Borba',
                accessLevel: 1,
              ),
              avatarImageProviderOverride: const _TestWorkspaceAvatarProvider(),
              secondaryPane: const Text('Desktop only inspector'),
              body: const Center(child: Text('Support tickets')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaWorkspaceShell.tabletRailKey), findsNothing);
        expect(find.byKey(AsodyaWorkspaceShell.sidebarKey), findsNothing);
        expect(
          find.byKey(AsodyaWorkspaceShell.secondaryPaneKey),
          findsNothing,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.mobileBottomBarKey),
          findsNothing,
        );
        expect(
          tester.getSize(find.byKey(AsodyaWorkspaceShell.topBarKey)).height,
          AsodyaSpacing.mobileHeaderHeight,
        );

        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerKey),
          findsOneWidget,
        );
        expect(
          tester.getSize(find.byKey(AsodyaWorkspaceShell.mobileDrawerKey)).width,
          AsodyaSpacing.tabletDrawerWidth,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerAccountHeaderKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerProfileShortcutKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerSupportShortcutKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerAdminShortcutKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerVersionLabelKey),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'mobile renders bottom bar and full drawer with X close button and ecosystem shortcuts',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<String> selectedIds = <String>[];
        final List<Uri> openedUris = <Uri>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaWorkspaceShell(
              app: AsodyaAppId.profile,
              items: sampleItems,
              activeItemId: 'inbox',
              version: '0.2.0',
              deployedAt: deployedAt,
              user: const AsodyaUserProfile(
                userUuidId: 'user-12',
                displayName: 'Wilson Borba',
                accessLevel: 0,
              ),
              avatarImageProviderOverride: const _TestWorkspaceAvatarProvider(),
              onSelectItem: (AsodyaWorkspaceNavItem item) =>
                  selectedIds.add(item.id),
              onOpenUri: openedUris.add,
              body: const Center(child: Text('Profile settings')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(AsodyaWorkspaceShell.mobileBottomBarKey),
          findsOneWidget,
        );
        expect(find.byKey(AsodyaWorkspaceShell.sidebarKey), findsNothing);
        expect(find.byKey(AsodyaWorkspaceShell.tabletRailKey), findsNothing);

        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.bottomNavItemKey('calendar')),
        );
        expect(selectedIds, <String>['calendar']);

        // Open mobile drawer.
        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerCloseKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.drawerAdminShortcutKey),
          findsNothing,
        );
        expect(
          find.text('v0.2.0 \u00B7 2026-12-26 18:00:00 ICT'),
          findsOneWidget,
        );

        await tester
            .tap(find.byKey(AsodyaWorkspaceShell.drawerSupportShortcutKey));
        await tester.pumpAndSettle();
        expect(
          openedUris.last.toString(),
          'https://supports.asodya.com?app=profile',
        );
      },
    );

    testWidgets(
      'propagates accessLevel override to desktop sidebar account panel and omits top-bar avatar',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final List<Uri> openedUris = <Uri>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaWorkspaceShell(
              app: AsodyaAppId.tasks,
              items: sampleItems,
              activeItemId: 'inbox',
              version: '0.3.0',
              deployedAt: deployedAt,
              accessLevel: 1,
              user: const AsodyaUserProfile(
                userUuidId: 'override-user-1',
                displayName: 'Wilson Borba',
                accessLevel: 0,
              ),
              avatarImageProviderOverride: const _TestWorkspaceAvatarProvider(),
              onOpenUri: openedUris.add,
              body: const Center(child: Text('Tasks workspace')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(AsodyaWorkspaceShell.topBarKey),
            matching: find.byType(AsodyaUserAvatar),
          ),
          findsNothing,
        );
        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountTriggerKey),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(AsodyaWorkspaceShell.adminShortcutKey),
          findsOneWidget,
        );
        await tester.tap(find.byKey(AsodyaWorkspaceShell.adminShortcutKey));
        await tester.pumpAndSettle();
        expect(openedUris.last.toString(), 'https://admin.asodya.com');
      },
    );

    testWidgets(
      'auth-first admin portal uses exact original asodya_logo.png and shows Admin shortcut',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaWorkspaceShell(
              app: AsodyaAppId.admin,
              items: sampleItems,
              activeItemId: 'inbox',
              version: '0.1.0',
              deployedAt: deployedAt,
              accessLevel: 1,
              user: const AsodyaUserProfile(
                userUuidId: 'admin-1',
                displayName: 'Wilson Borba',
                accessLevel: 1,
              ),
              avatarImageProviderOverride: const _TestWorkspaceAvatarProvider(),
              body: const Center(child: Text('Admin portal')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final AsodyaLogo logo = tester.widget<AsodyaLogo>(
          find.byType(AsodyaLogo).first,
        );
        expect(logo.resolvedAssetPath, AsodyaAppId.mainLogoAsset);
        await tester.tap(
          find.byKey(AsodyaWorkspaceShell.sidebarAccountTriggerKey),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(AsodyaWorkspaceShell.adminShortcutKey),
          findsOneWidget,
        );
      },
    );
  });
}
