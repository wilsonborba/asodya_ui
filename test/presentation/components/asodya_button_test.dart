import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaButton', () {
    testWidgets('renders all five variants with theme-appropriate brand tokens',
        (
      WidgetTester tester,
    ) async {
      // Dark theme limeConfirm uses fluorescent green with dark ink.
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(reducedMotion: true),
          home: Scaffold(
            body: Center(
              child: AsodyaButton(
                label: 'Confirm',
                variant: AsodyaButtonVariant.limeConfirm,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      AnimatedContainer surface = tester.widget<AnimatedContainer>(
        find.byKey(AsodyaButton.surfaceKey),
      );
      BoxDecoration decoration = surface.decoration! as BoxDecoration;
      expect(decoration.color, AsodyaColors.brandGreenDark);
      expect(
        tester.widget<Text>(find.text('Confirm')).style?.color,
        AsodyaColors.darkCanvas,
      );

      // Light theme limeConfirm uses dark forest emerald with white ink.
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(reducedMotion: true),
          home: Scaffold(
            body: Center(
              child: AsodyaButton(
                label: 'Confirm',
                variant: AsodyaButtonVariant.limeConfirm,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      surface = tester.widget<AnimatedContainer>(
        find.byKey(AsodyaButton.surfaceKey),
      );
      decoration = surface.decoration! as BoxDecoration;
      expect(decoration.color, AsodyaColors.brandGreenLight);
      expect(
        tester.widget<Text>(find.text('Confirm')).style?.color,
        AsodyaColors.ceramicWhite,
      );

      // Verify remaining variants render without errors.
      for (final AsodyaButtonVariant variant in const <AsodyaButtonVariant>[
        AsodyaButtonVariant.primary,
        AsodyaButtonVariant.secondary,
        AsodyaButtonVariant.ghost,
        AsodyaButtonVariant.danger,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(reducedMotion: true),
            home: Scaffold(
              body: Center(
                child: AsodyaButton(
                  label: variant.name,
                  variant: variant,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );
        expect(find.text(variant.name), findsOneWidget);
      }
    });

    testWidgets('shows clean ergonomic focus ring on keyboard focus', (
      WidgetTester tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );

      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(reducedMotion: true),
          home: Scaffold(
            body: Center(
              child: AsodyaButton(
                label: 'Sign In',
                focusNode: focusNode,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      AnimatedContainer ring = tester.widget<AnimatedContainer>(
        find.byKey(AsodyaButton.focusRingKey),
      );
      BoxDecoration ringDecoration = ring.decoration! as BoxDecoration;
      expect(
        (ringDecoration.border! as Border).top.color,
        Colors.transparent,
      );

      focusNode.requestFocus();
      await tester.pumpAndSettle();

      ring = tester.widget<AnimatedContainer>(
        find.byKey(AsodyaButton.focusRingKey),
      );
      ringDecoration = ring.decoration! as BoxDecoration;
      expect(
        (ringDecoration.border! as Border).top.color,
        AsodyaColors.darkTokens.focusRing,
      );
    });

    testWidgets('enforces 0px straight corners when accentEdge is specified', (
      WidgetTester tester,
    ) async {
      for (final AsodyaAccentEdge edge in AsodyaAccentEdge.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Center(
                child: AsodyaButton(
                  label: 'Action',
                  variant: AsodyaButtonVariant.secondary,
                  accentEdge: edge,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );

        final AnimatedContainer surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaButton.surfaceKey),
        );
        final BoxDecoration decoration = surface.decoration! as BoxDecoration;
        final BorderRadius radius = decoration.borderRadius! as BorderRadius;
        expect(AsodyaRadius.hasSharpCornersOnEdge(radius, edge), isTrue);
        expect(find.byKey(AsodyaButton.accentStripeKey), findsOneWidget);
      }
    });

    testWidgets(
        'handles loading and disabled states without invoking onPressed', (
      WidgetTester tester,
    ) async {
      int pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(),
          home: Scaffold(
            body: Column(
              children: <Widget>[
                AsodyaButton(
                  label: 'Loading',
                  loading: true,
                  onPressed: () => pressed++,
                ),
                const AsodyaButton(
                  label: 'Disabled',
                  onPressed: null,
                ),
                AsodyaButton(
                  label: 'Enabled',
                  onPressed: () => pressed++,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Loading'));
      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(pressed, 0);

      await tester.tap(find.text('Enabled'));
      await tester.pump();
      expect(pressed, 1);
    });

    testWidgets('keeps intrinsic width by default (AS3.RULE.01)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(),
          home: Scaffold(
            body: Center(
              child: AsodyaButton(
                label: 'Save',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final double width =
          tester.getSize(find.byKey(AsodyaButton.surfaceKey)).width;
      expect(width, lessThan(200));
    });
  });
}
