import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaBadge', () {
    testWidgets(
        'transitions from pastel rest fill to saturated hover on Dark and Light',
        (
      WidgetTester tester,
    ) async {
      final TestGesture gesture =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      for (final ThemeData theme in <ThemeData>[
        AsodyaTheme.dark(reducedMotion: true),
        AsodyaTheme.light(reducedMotion: true),
      ]) {
        final AsodyaColorTokens tokens =
            theme.extension<AsodyaThemeExtension>()!.colors;

        for (final AsodyaBadgeTone tone in AsodyaBadgeTone.values) {
          final AsodyaSemanticColorSet expected = tokens.semantic.forTone(tone);

          await gesture.moveTo(Offset.zero);
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Center(
                  child: AsodyaBadge(
                    label: tone.name,
                    tone: tone,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          AnimatedContainer box = tester.widget<AnimatedContainer>(
            find.byKey(AsodyaBadge.containerKey),
          );
          BoxDecoration decoration = box.decoration! as BoxDecoration;
          expect(decoration.color, expected.restFill);

          Text text = tester.widget<Text>(find.text(tone.name));
          expect(text.style?.color, expected.restInk);

          await gesture.moveTo(
            tester.getCenter(find.byKey(AsodyaBadge.containerKey)),
          );
          await tester.pumpAndSettle();

          box = tester.widget<AnimatedContainer>(
            find.byKey(AsodyaBadge.containerKey),
          );
          decoration = box.decoration! as BoxDecoration;
          expect(decoration.color, expected.hoverFill);

          text = tester.widget<Text>(find.text(tone.name));
          expect(text.style?.color, expected.hoverInk);
        }
      }
    });

    testWidgets('enforces 0px straight corners when accentEdge is set', (
      WidgetTester tester,
    ) async {
      for (final AsodyaAccentEdge edge in AsodyaAccentEdge.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: Scaffold(
              body: Center(
                child: AsodyaBadge(
                  label: 'Warning',
                  tone: AsodyaBadgeTone.warning,
                  accentEdge: edge,
                  uppercase: true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('WARNING'), findsOneWidget);
        expect(find.byKey(AsodyaBadge.accentStripeKey), findsOneWidget);

        final AnimatedContainer box = tester.widget<AnimatedContainer>(
          find.byKey(AsodyaBadge.containerKey),
        );
        final BoxDecoration decoration = box.decoration! as BoxDecoration;
        final BorderRadius radius = decoration.borderRadius! as BorderRadius;
        expect(AsodyaRadius.hasSharpCornersOnEdge(radius, edge), isTrue);
      }
    });

    testWidgets('handles optional onTap interaction', (
      WidgetTester tester,
    ) async {
      int count = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(),
          home: Scaffold(
            body: Center(
              child: AsodyaBadge(
                label: 'Active',
                tone: AsodyaBadgeTone.success,
                showDot: true,
                onTap: () => count++,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Active'));
      await tester.pump();
      expect(count, 1);
    });
  });
}
