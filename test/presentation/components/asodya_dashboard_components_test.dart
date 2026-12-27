import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Annotations-pattern dashboard components', () {
    testWidgets(
      'AsodyaWorkspaceSearchField displays shortcut badge when empty and clears on tap',
      (WidgetTester tester) async {
        final TextEditingController controller = TextEditingController();
        addTearDown(controller.dispose);
        String latestQuery = '';
        int clearCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: AsodyaWorkspaceSearchField(
                  controller: controller,
                  hintText: 'Search workspace items',
                  shortcutBadge: 'Ctrl + K',
                  onChanged: (String value) => latestQuery = value,
                  onClear: () => clearCalls++,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(AsodyaWorkspaceSearchField.shortcutBadgeKey),
          findsOneWidget,
        );
        expect(
          find.byKey(AsodyaWorkspaceSearchField.clearButtonKey),
          findsNothing,
        );

        await tester.enterText(
          find.byKey(AsodyaWorkspaceSearchField.inputKey),
          'audit',
        );
        await tester.pumpAndSettle();

        expect(latestQuery, 'audit');
        expect(
          find.byKey(AsodyaWorkspaceSearchField.shortcutBadgeKey),
          findsNothing,
        );
        expect(
          find.byKey(AsodyaWorkspaceSearchField.clearButtonKey),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(AsodyaWorkspaceSearchField.clearButtonKey),
        );
        await tester.pumpAndSettle();

        expect(controller.text, isEmpty);
        expect(latestQuery, isEmpty);
        expect(clearCalls, 1);
      },
    );

    testWidgets(
      'AsodyaWorkspaceHeader renders title, count badge, subtitle, actions, and toolbar cleanly at 320px',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: AsodyaWorkspaceHeader(
                  title: 'Security & Sessions',
                  subtitle: 'Inspect active logins and connected OAuth apps.',
                  countLabel: '12',
                  actions: <Widget>[
                    AsodyaButton(
                      label: 'New token',
                      size: AsodyaButtonSize.small,
                      onPressed: () {},
                    ),
                  ],
                  toolbar: AsodyaFilterBar<String>(
                    options: const <AsodyaFilterOption<String>>[
                      AsodyaFilterOption<String>(
                        value: 'all',
                        label: 'All',
                        count: 12,
                      ),
                      AsodyaFilterOption<String>(
                        value: 'active',
                        label: 'Active',
                        count: 8,
                      ),
                    ],
                    selectedValue: 'all',
                    onSelected: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaWorkspaceHeader.titleKey), findsOneWidget);
        expect(
          find.byKey(AsodyaWorkspaceHeader.countBadgeKey),
          findsOneWidget,
        );
        expect(find.text('12'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AsodyaMetricStrip enforces 0px accent corners and fits 320px, 390px, and 1280px',
      (WidgetTester tester) async {
        for (final double width in <double>[320, 390, 1280]) {
          tester.view.physicalSize = Size(width, 720);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            MaterialApp(
              theme: width == 390 ? AsodyaTheme.light() : AsodyaTheme.dark(),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: AsodyaMetricStrip(
                    tiles: <AsodyaMetricTile>[
                      AsodyaMetricTile(
                        label: 'Total',
                        value: '42',
                        hint: 'All records',
                        icon: AsodyaIcons.document,
                        accentEdge: AsodyaAccentEdge.top,
                        onTap: () {},
                      ),
                      const AsodyaMetricTile(
                        label: 'Verified',
                        value: '36',
                        hint: '86%',
                        icon: AsodyaIcons.checkCircle,
                        accentEdge: AsodyaAccentEdge.left,
                      ),
                      const AsodyaMetricTile(
                        label: 'Pending',
                        value: '6',
                        hint: '14%',
                        icon: AsodyaIcons.clock,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'width=$width');
        }
        addTearDown(tester.view.reset);

        final Iterable<AnimatedContainer> surfaces = tester
            .widgetList<AnimatedContainer>(
              find.byKey(AsodyaMetricTile.surfaceKey),
            );
        final List<AnimatedContainer> list = surfaces.toList();
        final BoxDecoration topEdgeBox = list[0].decoration! as BoxDecoration;
        final BoxDecoration leftEdgeBox = list[1].decoration! as BoxDecoration;
        expect(
          AsodyaRadius.hasSharpCornersOnEdge(
            topEdgeBox.borderRadius! as BorderRadius,
            AsodyaAccentEdge.top,
          ),
          isTrue,
        );
        expect(
          AsodyaRadius.hasSharpCornersOnEdge(
            leftEdgeBox.borderRadius! as BorderRadius,
            AsodyaAccentEdge.left,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'AsodyaWorkspaceCard supports metadata, status badge, expandable details, and 0px accent edge',
      (WidgetTester tester) async {
        bool tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Center(
                child: AsodyaWorkspaceCard(
                  title: 'Web Production Key',
                  subtitle: 'Updated 2026-12-27 09:00 ICT',
                  preview: 'Scoped read/write token for gateway verification.',
                  icon: AsodyaIcons.shield,
                  accentEdge: AsodyaAccentEdge.left,
                  selected: true,
                  statusBadge: const AsodyaBadge(
                    label: 'Active',
                    tone: AsodyaBadgeTone.success,
                  ),
                  metadata: const <Widget>[
                    AsodyaBadge(label: 'web'),
                    AsodyaBadge(label: 'v3'),
                  ],
                  trailing: IconButton(
                    icon: const AsodyaIcon(AsodyaIcons.edit, size: 16),
                    onPressed: () {},
                  ),
                  details: const Text('Last IP: 198.51.100.10'),
                  onTap: () => tapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Web Production Key'), findsOneWidget);
        expect(find.text('Last IP: 198.51.100.10'), findsOneWidget);
        final AnimatedContainer surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaWorkspaceCard.surfaceKey),
        );
        final BoxDecoration box = surface.decoration! as BoxDecoration;
        expect(
          AsodyaRadius.hasSharpCornersOnEdge(
            box.borderRadius! as BorderRadius,
            AsodyaAccentEdge.left,
          ),
          isTrue,
        );

        await tester.tap(find.text('Web Production Key'));
        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'AsodyaFilterBar, AsodyaSidebarStatusCard, and AsodyaPaginationBar handle interactions',
      (WidgetTester tester) async {
        String selectedFilter = 'all';
        bool gridView = false;
        int currentPage = 0;
        bool statusTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AsodyaFilterBar<String>(
                          options: const <AsodyaFilterOption<String>>[
                            AsodyaFilterOption<String>(
                              value: 'all',
                              label: 'All',
                              count: 15,
                            ),
                            AsodyaFilterOption<String>(
                              value: 'open',
                              label: 'Open',
                              count: 5,
                            ),
                          ],
                          selectedValue: selectedFilter,
                          isGridView: gridView,
                          onSelected: (String value) =>
                              setState(() => selectedFilter = value),
                          onToggleViewMode: (bool grid) =>
                              setState(() => gridView = grid),
                        ),
                        const SizedBox(height: 16),
                        AsodyaSidebarStatusCard(
                          title: 'Cloud sync',
                          subtitle: 'Synced just now',
                          tone: AsodyaSemanticTone.success,
                          onTap: () => statusTapped = true,
                        ),
                        const SizedBox(height: 16),
                        AsodyaPaginationBar(
                          page: currentPage,
                          totalPages: 3,
                          summaryText: 'Page ${currentPage + 1} of 3',
                          onPageChanged: (int next) =>
                              setState(() => currentPage = next),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(AsodyaFilterBar.optionKey('open')));
        await tester.tap(find.byKey(AsodyaFilterBar.viewGridKey));
        await tester.tap(find.byKey(AsodyaSidebarStatusCard.containerKey));
        await tester.tap(find.byKey(AsodyaPaginationBar.nextButtonKey));
        await tester.pumpAndSettle();

        expect(selectedFilter, 'open');
        expect(gridView, isTrue);
        expect(statusTapped, isTrue);
        expect(currentPage, 1);
        expect(find.text('Page 2 of 3'), findsOneWidget);

        await tester.tap(find.byKey(AsodyaPaginationBar.pageButtonKey(3)));
        await tester.pumpAndSettle();
        expect(currentPage, 2);

        await tester.tap(find.byKey(AsodyaPaginationBar.previousButtonKey));
        await tester.pumpAndSettle();
        expect(currentPage, 1);
      },
    );

    test('pure domain/core navigation and shell models have zero Flutter UI imports', () {
      for (final String path in <String>[
        'lib/core/asodya_urls.dart',
        'lib/domain/models/asodya_app_id.dart',
        'lib/domain/models/asodya_shell_models.dart',
        'lib/domain/services/legal_consent_service.dart',
      ]) {
        final String source = File(path).readAsStringSync();
        expect(source, isNot(contains('package:flutter/material.dart')));
        expect(source, isNot(contains('package:flutter/widgets.dart')));
        expect(source, isNot(contains('package:flutter/cupertino.dart')));
        expect(source, isNot(contains('../presentation/')));
      }
    });
  });
}
