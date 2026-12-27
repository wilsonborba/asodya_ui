import 'dart:ui' show PointerDeviceKind;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaCanvasSection', () {
    testWidgets(
      'renders cardless on L0 canvas with semantic header, bounded lead (640px), optional top divider, and responsive trailing',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        const Key headerKey = ValueKey<String>('custom_section_header');
        const Key trailingKey = ValueKey<String>('section_trailing');

        for (final Brightness brightness in Brightness.values) {
          for (final double width in <double>[320, 390, 1440]) {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(
              MaterialApp(
                theme: brightness == Brightness.dark
                    ? AsodyaTheme.dark()
                    : AsodyaTheme.light(),
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(AsodyaSpacing.lg),
                    child: AsodyaCanvasSection(
                      headerKey: headerKey,
                      title: 'Account Preferences',
                      lead:
                          'Manage your profile visibility, notification schedule, and default workspace behavior across Asodya applications without extra card wrappers.',
                      maxWidth: null,
                      trailing: AsodyaButton(
                        key: trailingKey,
                        label: 'Reset',
                        variant: AsodyaButtonVariant.secondary,
                        size: AsodyaButtonSize.small,
                        onPressed: () {},
                      ),
                      child: const Text('Form fields live here'),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason: 'brightness=${brightness.name}, width=$width',
            );
            expect(find.byType(AsodyaCard), findsNothing);
            expect(find.byType(Card), findsNothing);
            expect(
              find.byKey(AsodyaCanvasSection.topDividerKey),
              findsOneWidget,
            );
            expect(find.byKey(headerKey), findsOneWidget);

            final SemanticsNode titleSemantics = tester.getSemantics(
              find.byKey(AsodyaCanvasSection.titleKey),
            );
            expect(titleSemantics.flagsCollection.isHeader, isTrue);

            final Size leadSize = tester.getSize(
              find.byKey(AsodyaCanvasSection.leadKey),
            );
            expect(
              leadSize.width,
              lessThanOrEqualTo(AsodyaCanvasSection.maxLeadWidth),
            );

            final Offset titleTopLeft = tester.getTopLeft(
              find.byKey(AsodyaCanvasSection.titleKey),
            );
            final Offset trailingTopLeft = tester.getTopLeft(
              find.byKey(trailingKey),
            );
            if (width < AsodyaSpacing.tabletMinWidth) {
              expect(
                trailingTopLeft.dy,
                greaterThan(titleTopLeft.dy),
                reason: 'mobile stacks trailing below title at width=$width',
              );
            } else {
              expect(
                trailingTopLeft.dx,
                greaterThan(titleTopLeft.dx),
                reason: 'desktop places trailing to the right at width=$width',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'enforces default formMaxWidth (560px) and hides top divider when showTopDivider is false',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(),
            home: const Scaffold(
              body: AsodyaCanvasSection(
                title: 'Profile',
                showTopDivider: false,
                headerBottomSpacing: AsodyaSpacing.sm,
                padding: EdgeInsets.all(AsodyaSpacing.md),
                child: SizedBox(width: 900, height: 40, child: Text('Field')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaCanvasSection.topDividerKey), findsNothing);
        final Size sectionSize = tester.getSize(
          find.byKey(AsodyaCanvasSection.containerKey),
        );
        expect(
          sectionSize.width,
          AsodyaSpacing.formMaxWidth - (AsodyaSpacing.md * 2),
        );
      },
    );
  });

  group('AsodyaHairlineRow', () {
    testWidgets(
      'renders 3px sharp 0px-corner left stripe strictly when selected == true and respects minHeight across viewports and themes',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);

        for (final Brightness brightness in Brightness.values) {
          for (final double width in <double>[320, 390, 1440]) {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(
              MaterialApp(
                theme: brightness == Brightness.dark
                    ? AsodyaTheme.dark()
                    : AsodyaTheme.light(),
                home: Scaffold(
                  body: ListView(
                    children: <Widget>[
                      AsodyaHairlineRow(
                        leading: const AsodyaIcon(AsodyaIcons.document, size: 18),
                        title:
                            'Unselected workspace specification row with a long title for ellipsis check',
                        subtitle: 'Updated 2026-12-27 10:15 ICT',
                        statusBadge: const AsodyaBadge(
                          label: 'Draft',
                          tone: AsodyaBadgeTone.neutral,
                        ),
                        metadata: const <Widget>[
                          AsodyaBadge(label: 'v3'),
                          AsodyaBadge(label: 'web'),
                        ],
                        trailing: const AsodyaIcon(
                          AsodyaIcons.chevronRight,
                          size: 16,
                        ),
                        selected: false,
                        onTap: () {},
                      ),
                      AsodyaHairlineRow(
                        leading: const AsodyaIcon(AsodyaIcons.checkCircle, size: 18),
                        title: 'Selected row',
                        subtitle: 'Active item',
                        selected: true,
                        selectedAccentColor: AsodyaColors.brandCyanDark,
                        showBottomDivider: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason: 'brightness=${brightness.name}, width=$width',
            );

            // Strictly 1 accent stripe for the 1 selected row (0 for unselected).
            expect(find.byKey(AsodyaHairlineRow.accentStripeKey), findsOneWidget);
            expect(find.byKey(AsodyaHairlineRow.bottomDividerKey), findsOneWidget);

            final Size stripeSize = tester.getSize(
              find.byKey(AsodyaHairlineRow.accentStripeKey),
            );
            expect(stripeSize.width, AsodyaRadius.accentStripeThickness);

            final ColoredBox stripe = tester.widget<ColoredBox>(
              find.byKey(AsodyaHairlineRow.accentStripeKey),
            );
            expect(stripe.color, AsodyaColors.brandCyanDark);

            final List<AnimatedContainer> surfaces = tester
                .widgetList<AnimatedContainer>(
                  find.byKey(AsodyaHairlineRow.surfaceKey),
                )
                .toList();
            final BoxDecoration selectedBox =
                surfaces[1].decoration! as BoxDecoration;
            expect(selectedBox.borderRadius, BorderRadius.zero);

            for (final AnimatedContainer surface in surfaces) {
              expect(
                tester.getSize(find.byWidget(surface)).height,
                greaterThanOrEqualTo(52.0),
              );
            }
          }
        }
      },
    );

    testWidgets(
      'applies subtle hover surface shift and visible focus ring on interaction',
      (WidgetTester tester) async {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );

        final FocusNode focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        int taps = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(reducedMotion: true),
            home: Scaffold(
              body: Center(
                child: AsodyaHairlineRow(
                  title: 'Interactive row',
                  subtitle: 'Press or hover',
                  focusNode: focusNode,
                  onTap: () => taps++,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaHairlineRow.accentStripeKey), findsNothing);

        AnimatedContainer surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaHairlineRow.surfaceKey),
        );
        BoxDecoration box = surface.decoration! as BoxDecoration;
        expect(box.color, Colors.transparent);
        expect(box.border, isNull);

        // Hover shifts surface to surfaceL2.withValues(alpha: 0.6).
        final TestGesture mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(
          tester.getCenter(find.byKey(AsodyaHairlineRow.surfaceKey)),
        );
        await tester.pumpAndSettle();

        surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaHairlineRow.surfaceKey),
        );
        box = surface.decoration! as BoxDecoration;
        expect(
          box.color,
          AsodyaColors.darkTokens.surfaceL2.withValues(alpha: 0.6),
        );

        // Keyboard focus renders visible focusRing border.
        focusNode.requestFocus();
        await tester.pumpAndSettle();

        surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaHairlineRow.surfaceKey),
        );
        box = surface.decoration! as BoxDecoration;
        expect(
          (box.border! as Border).top.color,
          AsodyaColors.darkTokens.focusRing,
        );

        await tester.tap(find.text('Interactive row'));
        await tester.pumpAndSettle();
        expect(taps, 1);
      },
    );
  });
}
