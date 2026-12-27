import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  final DateTime deployedAt = DateTime.parse('2026-12-27T11:45:00+07:00');

  group('AsodyaThemeToggle', () {
    testWidgets(
      'renders 44x44 button with Sun in dark mode, Moon in light mode, and labeled drawerRow',
      (WidgetTester tester) async {
        int taps = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  AsodyaThemeToggle(onPressed: () => taps++),
                  AsodyaThemeToggle.drawerRow(onPressed: () => taps++),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Size btnSize =
            tester.getSize(find.byKey(AsodyaThemeToggle.buttonKey));
        expect(btnSize.width, greaterThanOrEqualTo(44.0));
        expect(btnSize.height, greaterThanOrEqualTo(44.0));
        expect(find.byTooltip('Switch to Light Mode'), findsOneWidget);
        expect(find.text('Light Mode'), findsOneWidget);
        expect(find.text('Dark'), findsOneWidget);

        await tester.tap(find.byKey(AsodyaThemeToggle.buttonKey));
        await tester.tap(find.byKey(AsodyaThemeToggle.drawerRowKey));
        expect(taps, 2);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  AsodyaThemeToggle(onPressed: () {}),
                  AsodyaThemeToggle.drawerRow(onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip('Switch to Dark Mode'), findsOneWidget);
        expect(find.text('Dark Mode'), findsOneWidget);
        expect(find.text('Light'), findsOneWidget);
      },
    );
  });

  group('AsodyaLanguageSelector', () {
    testWidgets(
      'opens L1 popover with 44px rows, selects language, and dismisses on Esc or outside tap',
      (WidgetTester tester) async {
        _setViewport(tester, const Size(1280, 800));
        String activeLang = 'en';

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: StatefulBuilder(
              builder: (BuildContext context, StateSetter setLocalState) {
                return Scaffold(
                  body: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: AsodyaLanguageSelector(
                        activeLanguageCode: activeLang,
                        onSelected: (String code) =>
                            setLocalState(() => activeLang = code),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('EN'), findsOneWidget);
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsNothing);

        // Open popover and select Thai.
        await tester.tap(find.byKey(AsodyaLanguageSelector.buttonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsOneWidget);
        expect(
          tester
              .getSize(find.byKey(AsodyaLanguageSelector.optionKey('en')))
              .height,
          44.0,
        );
        expect(find.text('English (EN)'), findsOneWidget);
        expect(find.text('Portugues (PT)'), findsOneWidget);
        expect(find.text('\u0E44\u0E17\u0E22 (TH)'), findsOneWidget);

        await tester.tap(find.byKey(AsodyaLanguageSelector.optionKey('th')));
        await tester.pumpAndSettle();
        expect(activeLang, 'th');
        expect(find.text('TH'), findsOneWidget);
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsNothing);

        // Re-open and close on outside barrier tap.
        await tester.tap(find.byKey(AsodyaLanguageSelector.buttonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsNothing);

        // Re-open and close on Escape key.
        await tester.tap(find.byKey(AsodyaLanguageSelector.buttonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaLanguageSelector.popoverKey), findsNothing);
      },
    );

    testWidgets(
      'segmented drawer control renders EN | PT | TH at 44px height and switches selection',
      (WidgetTester tester) async {
        String activeLang = 'en';

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: StatefulBuilder(
              builder: (BuildContext context, StateSetter setLocalState) {
                return Scaffold(
                  body: SizedBox(
                    width: 260,
                    child: AsodyaLanguageSelector.segmented(
                      activeLanguageCode: activeLang,
                      onSelected: (String code) =>
                          setLocalState(() => activeLang = code),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Language'), findsOneWidget);
        expect(
          tester.getSize(find.byKey(AsodyaLanguageSelector.segmentedBarKey)).height,
          44.0,
        );
        await tester.tap(find.byKey(AsodyaLanguageSelector.segmentKey('pt')));
        await tester.pumpAndSettle();
        expect(activeLang, 'pt');
      },
    );
  });

  group('AsodyaPortalAuthGate', () {
    testWidgets(
      'renders cleanly across 320px to 1440px in Light and Dark themes without auto-redirecting',
      (WidgetTester tester) async {
        const List<Size> viewports = <Size>[
          Size(320, 640),
          Size(390, 844),
          Size(768, 1024),
          Size(1440, 900),
        ];

        for (final ThemeMode mode in <ThemeMode>[
          ThemeMode.light,
          ThemeMode.dark,
        ]) {
          for (final Size viewport in viewports) {
            _setViewport(tester, viewport);
            await tester.pumpWidget(
              MaterialApp(
                theme: mode == ThemeMode.dark
                    ? AsodyaTheme.dark()
                    : AsodyaTheme.light(),
                home: AsodyaPortalAuthGate(
                  app: AsodyaAppId.supports,
                  headline: 'Asodya Support Portal',
                  description:
                      'Sign in to open tickets, track responses, and review account alerts.',
                  contextNotice: 'Prefilled for Tasks support request.',
                  version: '1.1.0',
                  deployedAt: deployedAt,
                  activeLanguageCode: 'en',
                  onSelectLanguage: (_) {},
                  onToggleTheme: () {},
                  onSignIn: () {},
                  onOpenUri: (_) {},
                  visual: const DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xFF171920)),
                    child: SizedBox(width: 240, height: 200),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason: 'mode=${mode.name}, viewport=$viewport',
            );
            expect(find.byKey(AsodyaPortalAuthGate.signInButtonKey), findsOneWidget);
            expect(find.byKey(AsodyaPortalAuthGate.contextNoticeKey), findsOneWidget);
            expect(find.byKey(AsodyaPortalAuthGate.visualSlotKey), findsOneWidget);
            // Zero decorative accent stripes in default calm gate state.
            expect(find.byKey(AsodyaCard.accentStripeKey), findsNothing);
            // Supports portal suppresses circular Support footer link.
            expect(find.byKey(AsodyaFooter.linkKey('support')), findsNothing);

            if (viewport.width >= AsodyaSpacing.desktopMinWidth) {
              expect(
                tester
                    .getSize(find.byKey(AsodyaPortalAuthGate.topBarKey))
                    .height,
                AsodyaSpacing.publicDesktopTopBarHeight,
              );
              expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsOneWidget);
              expect(find.byKey(AsodyaThemeToggle.buttonKey), findsOneWidget);
              expect(
                find.byKey(AsodyaPortalAuthGate.mobileMenuButtonKey),
                findsNothing,
              );
            } else {
              expect(
                tester
                    .getSize(find.byKey(AsodyaPortalAuthGate.topBarKey))
                    .height,
                AsodyaSpacing.mobileHeaderHeight,
              );
              expect(
                find.byKey(AsodyaLanguageSelector.buttonKey),
                findsNothing,
              );
              expect(find.byKey(AsodyaThemeToggle.buttonKey), findsNothing);
              expect(
                find.byKey(AsodyaPortalAuthGate.mobileMenuButtonKey),
                findsOneWidget,
              );
              await tester.tap(
                find.byKey(AsodyaPortalAuthGate.mobileMenuButtonKey),
              );
              await tester.pumpAndSettle();
              expect(
                find.byKey(AsodyaPortalAuthGate.mobileDrawerKey),
                findsOneWidget,
              );
              expect(
                tester
                    .getSize(find.byKey(AsodyaPortalAuthGate.mobileDrawerKey))
                    .width,
                AsodyaSpacing.drawerWidthFor(viewport.width),
              );
              expect(find.text('PREFERENCES'), findsOneWidget);
              expect(
                find.byKey(AsodyaLanguageSelector.segmentedBarKey),
                findsOneWidget,
              );
              expect(
                find.byKey(AsodyaThemeToggle.drawerRowKey),
                findsOneWidget,
              );
              await tester.tap(
                find.byKey(AsodyaPortalAuthGate.mobileDrawerCloseKey),
              );
              await tester.pumpAndSettle();
            }
          }
        }
      },
    );

    testWidgets(
      'supports checking, error alert, and admin accessDenied states',
      (WidgetTester tester) async {
        _setViewport(tester, const Size(1280, 800));
        int signInCalls = 0;
        int signOutCalls = 0;

        // 1. Checking session state keeps layout calm and disables Sign In CTA.
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPortalAuthGate(
              app: AsodyaAppId.profile,
              headline: 'Your Asodya Identity',
              description: 'Manage your profile details and connected apps.',
              version: '1.2.0',
              deployedAt: deployedAt,
              isCheckingSession: true,
              onSignIn: () => signInCalls++,
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Checking session...'), findsOneWidget);
        await tester.tap(find.byKey(AsodyaPortalAuthGate.signInButtonKey));
        expect(signInCalls, 0);

        // 2. Error state shows calm danger alert banner and enables Sign In.
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPortalAuthGate(
              app: AsodyaAppId.profile,
              headline: 'Your Asodya Identity',
              description: 'Manage your profile details and connected apps.',
              version: '1.2.0',
              deployedAt: deployedAt,
              errorMessage: 'Session expired. Please sign in again.',
              onSignIn: () => signInCalls++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaPortalAuthGate.errorBannerKey), findsOneWidget);
        await tester.tap(find.byKey(AsodyaPortalAuthGate.signInButtonKey));
        expect(signInCalls, 1);

        // 3. AccessDenied state for non-admin account on admin.asodya.com.
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: AsodyaPortalAuthGate(
              app: AsodyaAppId.admin,
              headline: 'Asodya Administration',
              description: 'Manage platform operations.',
              version: '1.0.0',
              deployedAt: deployedAt,
              accessDenied: true,
              onSignIn: () {},
              onSignOut: () => signOutCalls++,
              onOpenUri: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AsodyaPortalAuthGate.accessDeniedKey), findsOneWidget);
        expect(find.byKey(AsodyaPortalAuthGate.signOutButtonKey), findsOneWidget);
        await tester.tap(find.byKey(AsodyaPortalAuthGate.signOutButtonKey));
        expect(signOutCalls, 1);
      },
    );
  });

  group('Shell Language + Theme Ordering (AS3.CHROME.CONTROLS.01)', () {
    testWidgets(
      'AsodyaPublicShell places Language strictly left of Theme strictly left of Sign In on desktop, and separates both in mobile PREFERENCES drawer',
      (WidgetTester tester) async {
        _setViewport(tester, const Size(1280, 800));
        String lang = 'en';

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaPublicShell(
              app: AsodyaAppId.annotations,
              version: '0.4.0',
              deployedAt: deployedAt,
              activeLanguageCode: lang,
              onSelectLanguage: (String code) => lang = code,
              onToggleTheme: () {},
              onSignIn: () {},
              body: const Text('Annotations landing'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Offset langPos =
            tester.getTopLeft(find.byKey(AsodyaLanguageSelector.buttonKey));
        final Offset themePos =
            tester.getTopLeft(find.byKey(AsodyaPublicShell.themeToggleKey));
        final Offset signInPos =
            tester.getTopLeft(find.byKey(AsodyaPublicShell.signInButtonKey));

        expect(langPos.dx, lessThan(themePos.dx));
        expect(themePos.dx, lessThan(signInPos.dx));

        // Mobile (390px) and Tablet Option A (768px) strictly show 56px 2-element top bar and right drawer.
        for (final double vw in <double>[390.0, 768.0]) {
          _setViewport(tester, Size(vw, 900));
          await tester.pumpAndSettle();
          final Finder topBar = find.byKey(AsodyaPublicShell.topBarKey);
          expect(
            tester.getSize(topBar).height,
            AsodyaSpacing.mobileHeaderHeight,
          );
          expect(
            find.descendant(
              of: topBar,
              matching: find.byKey(AsodyaPublicShell.brandButtonKey),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: topBar,
              matching: find.byKey(AsodyaPublicShell.mobileMenuButtonKey),
            ),
            findsOneWidget,
          );
          expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsNothing);
          expect(find.byKey(AsodyaPublicShell.themeToggleKey), findsNothing);
          expect(find.byKey(AsodyaPublicShell.signInButtonKey), findsNothing);

          await tester.tap(find.byKey(AsodyaPublicShell.mobileMenuButtonKey));
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byKey(AsodyaPublicShell.mobileDrawerKey)).width,
            AsodyaSpacing.drawerWidthFor(vw),
          );
          expect(
            find.byKey(AsodyaPublicShell.drawerSignInButtonKey),
            findsOneWidget,
          );
          expect(find.text('PREFERENCES'), findsOneWidget);
          expect(
            find.byKey(AsodyaLanguageSelector.segmentedBarKey),
            findsOneWidget,
          );
          expect(find.byKey(AsodyaThemeToggle.drawerRowKey), findsOneWidget);
          await tester.tap(find.byKey(AsodyaLanguageSelector.segmentKey('th')));
          await tester.pumpAndSettle();
          expect(lang, 'th');
          await tester.tap(find.byKey(AsodyaPublicShell.mobileDrawerCloseKey));
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'AsodyaWorkspaceShell enforces AS3.CHROME.MATRIX.01 across 390px, 768px (Tablet Option A), and 1440px (Cortex left sidebar)',
      (WidgetTester tester) async {
        String lang = 'en';
        int themeToggles = 0;
        int signOutCalls = 0;

        Future<void> pumpWorkspace(Size size) async {
          _setViewport(tester, size);
          await tester.pumpWidget(
            MaterialApp(
              theme: AsodyaTheme.dark(),
              home: StatefulBuilder(
                builder: (BuildContext context, StateSetter setLocalState) {
                  return AsodyaWorkspaceShell(
                    app: AsodyaAppId.tasks,
                    items: const <AsodyaWorkspaceNavItem>[
                      AsodyaWorkspaceNavItem(
                        id: 'today',
                        label: 'Today',
                        icon: AsodyaIcons.calendar,
                        showInMobileBottomBar: true,
                      ),
                      AsodyaWorkspaceNavItem(
                        id: 'board',
                        label: 'Board',
                        icon: AsodyaIcons.kanban,
                        showInMobileBottomBar: true,
                      ),
                    ],
                    activeItemId: 'today',
                    version: '1.5.0',
                    deployedAt: deployedAt,
                    activeLanguageCode: lang,
                    onSelectLanguage: (String code) =>
                        setLocalState(() => lang = code),
                    onToggleTheme: () => themeToggles++,
                    onSignOut: () => signOutCalls++,
                    primaryAction: AsodyaButton(
                      label: 'New Task',
                      size: AsodyaButtonSize.small,
                      onPressed: () {},
                    ),
                    sidebarPreferencesExtra: const Text('Extra user setting'),
                    user: const AsodyaUserProfile(
                      userUuidId: 'user-1',
                      displayName: 'Wilson Borba',
                      email: 'wilson@asodya.com',
                      accessLevel: 1,
                    ),
                    body: const Text('Tasks body'),
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // 1. Desktop 1440x900: minimal 56px top bar with ZERO Theme/Language/Avatar/Burger;
        //    left sidebar owns expandable bottom-left Profile + Theme + EN|PT|TH + Sign Out.
        await pumpWorkspace(const Size(1440, 900));
        final Finder desktopTopBar = find.byKey(AsodyaWorkspaceShell.topBarKey);
        expect(
          tester.getSize(desktopTopBar).height,
          AsodyaSpacing.workspaceDesktopTopBarHeight,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.primaryActionKey),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: desktopTopBar,
            matching: find.byKey(AsodyaLanguageSelector.buttonKey),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: desktopTopBar,
            matching: find.byType(AsodyaThemeToggle),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: desktopTopBar,
            matching: find.byType(AsodyaUserAvatar),
          ),
          findsNothing,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
          findsNothing,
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
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceShell.themeToggleKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaLanguageSelector.segmentedBarKey),
          findsOneWidget,
        );
        expect(find.text('Extra user setting'), findsOneWidget);
        expect(
          find.byKey(AsodyaWorkspaceShell.sidebarSignOutKey),
          findsOneWidget,
        );

        await tester.tap(find.byKey(AsodyaThemeToggle.drawerRowKey));
        await tester.tap(find.byKey(AsodyaLanguageSelector.segmentKey('pt')));
        await tester.tap(find.byKey(AsodyaWorkspaceShell.sidebarSignOutKey));
        await tester.pumpAndSettle();
        expect(themeToggles, 1);
        expect(lang, 'pt');
        expect(signOutCalls, 1);

        // 2. Mobile (390x844) & Tablet Option A (768x1024): NO tablet rail, strictly 2-element 56px top bar,
        //    right endDrawer (288px / 300px) with account header, shortcuts, Sign Out, PREFERENCES, and version.
        for (final Size vp in const <Size>[Size(390, 844), Size(768, 1024)]) {
          await pumpWorkspace(vp);
          expect(find.byKey(AsodyaWorkspaceShell.sidebarKey), findsNothing);
          expect(find.byKey(AsodyaWorkspaceShell.tabletRailKey), findsNothing);

          final Finder topBar = find.byKey(AsodyaWorkspaceShell.topBarKey);
          expect(
            tester.getSize(topBar).height,
            AsodyaSpacing.mobileHeaderHeight,
          );
          expect(
            find.descendant(
              of: topBar,
              matching: find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: topBar,
              matching: find.byType(AsodyaUserAvatar),
            ),
            findsNothing,
          );
          expect(
            find.descendant(
              of: topBar,
              matching: find.byKey(AsodyaWorkspaceShell.primaryActionKey),
            ),
            findsNothing,
          );

          await tester.tap(
            find.byKey(AsodyaWorkspaceShell.mobileDrawerButtonKey),
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .getSize(find.byKey(AsodyaWorkspaceShell.mobileDrawerKey))
                .width,
            AsodyaSpacing.drawerWidthFor(vp.width),
          );
          expect(
            find.byKey(AsodyaWorkspaceShell.drawerAccountHeaderKey),
            findsOneWidget,
          );
          expect(
            find.byKey(AsodyaWorkspaceShell.drawerSignOutKey),
            findsOneWidget,
          );
          expect(
            find.byKey(AsodyaLanguageSelector.segmentedBarKey),
            findsOneWidget,
          );
          expect(find.byKey(AsodyaThemeToggle.drawerRowKey), findsOneWidget);
          await tester.tap(
            find.byKey(AsodyaWorkspaceShell.mobileDrawerCloseKey),
          );
          await tester.pumpAndSettle();
        }
      },
    );
  });
}
