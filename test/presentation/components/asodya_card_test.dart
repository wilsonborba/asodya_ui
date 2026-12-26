import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaCard', () {
    testWidgets(
        'enforces 0px straight corners on every accentEdge (AS3.RULE.02)', (
      WidgetTester tester,
    ) async {
      for (final AsodyaAccentEdge edge in AsodyaAccentEdge.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: AsodyaCard(
                accentEdge: edge,
                accentColor: AsodyaColors.brandCyanDark,
                child: const Text('Accented card'),
              ),
            ),
          ),
        );

        final AnimatedContainer surface = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaCard.surfaceKey),
        );
        final BoxDecoration decoration = surface.decoration! as BoxDecoration;
        final BorderRadius radius = decoration.borderRadius! as BorderRadius;

        expect(
          AsodyaRadius.hasSharpCornersOnEdge(radius, edge),
          isTrue,
          reason: 'Expected sharp 0px corners on ${edge.name} edge',
        );
        expect(find.byKey(AsodyaCard.accentStripeKey), findsOneWidget);

        final ColoredBox stripe = tester.widget<ColoredBox>(
          find.byKey(AsodyaCard.accentStripeKey),
        );
        expect(stripe.color, AsodyaColors.brandCyanDark);
      }
    });

    testWidgets('uses uniform 8px card corners when accentEdge is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(),
          home: const Scaffold(
            body: AsodyaCard(
              child: Text('Standard card'),
            ),
          ),
        ),
      );

      final AnimatedContainer surface = tester.widget<AnimatedContainer>(
        find.byKey(AsodyaCard.surfaceKey),
      );
      final BoxDecoration decoration = surface.decoration! as BoxDecoration;
      expect(decoration.borderRadius, AsodyaRadius.cardBorder);
      expect(find.byKey(AsodyaCard.accentStripeKey), findsNothing);
    });

    testWidgets(
        'caps width to fixed intrinsic maxWidth on wide desktop (AS3.RULE.01)',
        (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(),
          home: const Scaffold(
            body: AsodyaCard(
              child: SizedBox(width: 1200, height: 80),
            ),
          ),
        ),
      );

      final Size surfaceSize =
          tester.getSize(find.byKey(AsodyaCard.surfaceKey));
      expect(surfaceSize.width, AsodyaSpacing.cardDefaultMaxWidth);
    });

    testWidgets('supports custom maxWidth and interactive tap callback', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(),
          home: Scaffold(
            body: AsodyaCard(
              maxWidth: 360,
              onTap: () => taps++,
              child: const SizedBox(width: 600, height: 60, child: Text('Tap')),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(AsodyaCard.surfaceKey)).width,
        360.0,
      );

      await tester.tap(find.text('Tap'));
      await tester.pump();
      expect(taps, 1);
    });
  });
}
