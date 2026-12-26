import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaRadius asymmetric accent-corner law (AS3.RULE.02)', () {
    test('standard Fluent radii match specification', () {
      expect(AsodyaRadius.tag, 4.0);
      expect(AsodyaRadius.control, 6.0);
      expect(AsodyaRadius.card, 8.0);
      expect(AsodyaRadius.modal, 12.0);
    });

    test('null accentEdge rounds all four corners uniformly', () {
      final BorderRadius radius = AsodyaRadius.forAccentEdge(null);
      expect(radius, const BorderRadius.all(Radius.circular(8.0)));
    });

    test('top accentEdge forces topLeft and topRight to 0px', () {
      final BorderRadius radius = AsodyaRadius.forAccentEdge(
        AsodyaAccentEdge.top,
      );
      expect(radius.topLeft, Radius.zero);
      expect(radius.topRight, Radius.zero);
      expect(radius.bottomLeft, const Radius.circular(8.0));
      expect(radius.bottomRight, const Radius.circular(8.0));
      expect(
        AsodyaRadius.hasSharpCornersOnEdge(radius, AsodyaAccentEdge.top),
        isTrue,
      );
    });

    test('bottom accentEdge forces bottomLeft and bottomRight to 0px', () {
      final BorderRadius radius = AsodyaRadius.forAccentEdge(
        AsodyaAccentEdge.bottom,
      );
      expect(radius.topLeft, const Radius.circular(8.0));
      expect(radius.topRight, const Radius.circular(8.0));
      expect(radius.bottomLeft, Radius.zero);
      expect(radius.bottomRight, Radius.zero);
      expect(
        AsodyaRadius.hasSharpCornersOnEdge(radius, AsodyaAccentEdge.bottom),
        isTrue,
      );
    });

    test('left accentEdge forces topLeft and bottomLeft to 0px', () {
      final BorderRadius radius = AsodyaRadius.forAccentEdge(
        AsodyaAccentEdge.left,
      );
      expect(radius.topLeft, Radius.zero);
      expect(radius.bottomLeft, Radius.zero);
      expect(radius.topRight, const Radius.circular(8.0));
      expect(radius.bottomRight, const Radius.circular(8.0));
      expect(
        AsodyaRadius.hasSharpCornersOnEdge(radius, AsodyaAccentEdge.left),
        isTrue,
      );
    });

    test('right accentEdge forces topRight and bottomRight to 0px', () {
      final BorderRadius radius = AsodyaRadius.forAccentEdge(
        AsodyaAccentEdge.right,
      );
      expect(radius.topLeft, const Radius.circular(8.0));
      expect(radius.bottomLeft, const Radius.circular(8.0));
      expect(radius.topRight, Radius.zero);
      expect(radius.bottomRight, Radius.zero);
      expect(
        AsodyaRadius.hasSharpCornersOnEdge(radius, AsodyaAccentEdge.right),
        isTrue,
      );
    });
  });
}
