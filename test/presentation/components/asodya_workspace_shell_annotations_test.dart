import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime deployedAt = DateTime.parse('2026-12-27T09:00:00+07:00');

  const List<AsodyaSidebarSection> sections = <AsodyaSidebarSection>[
    AsodyaSidebarSection(
      id: 'workspace',
      title: 'Workspace',
      items: <AsodyaWorkspaceNavItem>[
        AsodyaWorkspaceNavItem(
          id: 'overview',
          label: 'Overview',
          icon: AsodyaIcons.dashboard,
          badgeLabel: '14',
        ),
        AsodyaWorkspaceNavItem(
          id: 'items',
          label: 'Items',
          icon: AsodyaIcons.document,
        ),
      ],
    ),
    AsodyaSidebarSection(
      id: 'filters',
      title: 'Views',
      items: <AsodyaWorkspaceNavItem>[
        AsodyaWorkspaceNavItem(
          id: 'tags',
          label: 'Tags',
          icon: AsodyaIcons.link,
        ),
        AsodyaWorkspaceNavItem(
          id: 'published',
          label: 'Published',
          icon: AsodyaIcons.cloud,
        ),
      ],
    ),
  ];

  group('AsodyaWorkspaceShell Annotations pattern', () {
    for (final Brightness brightness in Brightness.values) {
      for (final double width in <double>[320, 390, 768, 1280, 1440]) {
        testWidgets(
          'renders cleanly at ${width.toInt()}px in ${brightness.name} mode without overflow',
          (WidgetTester tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            final TextEditingController searchController =
                TextEditingController();
            addTearDown(searchController.dispose);

            await tester.pumpWidget(
              MaterialApp(
                theme: brightness == Brightness.dark
                    ? AsodyaTheme.dark()
                    : AsodyaTheme.light(),
                home: AsodyaWorkspaceShell(
                  app: AsodyaAppId.profile,
                  sidebarSections: sections,
                  activeItemId: 'overview',
                  proportionalSidebar: true,
                  useEndDrawer: true,
                  version: '0.2.0',
                  deployedAt: deployedAt,
                  searchController: searchController,
                  searchHint: 'Search profile...',
                  searchShortcutBadge: 'Ctrl + K',
                  onSearchChanged: (_) {},
                  primaryAction: AsodyaButton(
                    label: 'New Entry',
                    size: AsodyaButtonSize.small,
                    onPressed: () {},
                  ),
                  sidebarStatusCard: const AsodyaSidebarStatusCard(
                    title: 'Sync active',
                    subtitle: 'Connected to Redis + Postgres',
                    tone: AsodyaSemanticTone.success,
                  ),
                  user: const AsodyaUserProfile(
                    userUuidId: '2117f5d504ce4d75ab516f313b81bdda',
                    displayName: 'Wilson Borba',
                    avatarUrl:
                        '/user/avatar/v1/2117f5d504ce4d75ab516f313b81bdda?v=77e7478b0afc47688c86fd9a09f89c37',
                  ),
                  onToggleTheme: () {},
                  body: const Padding(
                    padding: EdgeInsets.all(24),
                    child: AsodyaWorkspaceHeader(
                      title: 'Account Dashboard',
                      countLabel: '14',
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);

            if (width >= 1024) {
              final double sidebarW = tester
                  .getSize(find.byKey(AsodyaWorkspaceShell.sidebarKey))
                  .width;
              expect(
                sidebarW,
                AsodyaWorkspaceShell.proportionalSidebarWidthFor(width),
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.sidebarStatusCardKey),
                findsOneWidget,
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.topBarSearchKey),
                findsOneWidget,
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.primaryActionKey),
                findsOneWidget,
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.versionLabelKey),
                findsOneWidget,
              );
            } else {
              final Size toggleSize = tester.getSize(
                find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
              );
              expect(toggleSize, const Size(44, 44));

              await tester.tap(
                find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
              );
              await tester.pumpAndSettle();

              expect(
                find.byKey(AsodyaWorkspaceShell.mobileDrawerKey),
                findsOneWidget,
              );
              final double drawerW = tester
                  .getSize(find.byKey(AsodyaWorkspaceShell.mobileDrawerKey))
                  .width;
              expect(
                drawerW,
                AsodyaWorkspaceShell.mobileDrawerWidth.clamp(240.0, width),
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.drawerStatusCardKey),
                findsOneWidget,
              );
              expect(
                find.byKey(AsodyaWorkspaceShell.drawerVersionLabelKey),
                findsOneWidget,
              );
              expect(tester.takeException(), isNull);

              await tester.tap(
                find.byKey(AsodyaWorkspaceShell.mobileDrawerCloseKey),
              );
              await tester.pumpAndSettle();
            }
          },
        );
      }
    }
  });
}
