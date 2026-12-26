import 'package:flutter/widgets.dart';

/// Identifies which side of a component carries a colored accent stripe.
enum AsodyaAccentEdge {
  top,
  right,
  bottom,
  left,
}

/// Canonical Asodya v3 corner radius tokens and asymmetric accent-corner helper
/// (`AS3.RULE.02`).
///
/// Standard geometry uses calm Fluent radii (`4px` tags, `6px` controls,
/// `8px` cards, `12px` modals). Whenever any edge carries a colored accent
/// stripe, the two corners touching that edge are forced to `0px`.
abstract final class AsodyaRadius {
  static const double none = 0.0;
  static const double tag = 4.0;
  static const double control = 6.0;
  static const double card = 8.0;
  static const double modal = 12.0;

  static const double accentStripeThickness = 3.0;
  static const double badgeAccentStripeThickness = 2.0;

  static const BorderRadius tagBorder = BorderRadius.all(
    Radius.circular(tag),
  );
  static const BorderRadius controlBorder = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius modalBorder = BorderRadius.all(
    Radius.circular(modal),
  );

  /// Computes a [BorderRadius] that enforces strict `0px` corners on the two
  /// corners touching [accentEdge] per `AS3.RULE.02`.
  static BorderRadius forAccentEdge(
    AsodyaAccentEdge? accentEdge, {
    double baseRadius = card,
  }) {
    final Radius rounded = Radius.circular(baseRadius);
    switch (accentEdge) {
      case null:
        return BorderRadius.all(rounded);
      case AsodyaAccentEdge.top:
        return BorderRadius.only(
          topLeft: Radius.zero,
          topRight: Radius.zero,
          bottomLeft: rounded,
          bottomRight: rounded,
        );
      case AsodyaAccentEdge.bottom:
        return BorderRadius.only(
          topLeft: rounded,
          topRight: rounded,
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        );
      case AsodyaAccentEdge.left:
        return BorderRadius.only(
          topLeft: Radius.zero,
          topRight: rounded,
          bottomLeft: Radius.zero,
          bottomRight: rounded,
        );
      case AsodyaAccentEdge.right:
        return BorderRadius.only(
          topLeft: rounded,
          topRight: Radius.zero,
          bottomLeft: rounded,
          bottomRight: Radius.zero,
        );
    }
  }

  /// Returns true when both corners touching [accentEdge] in [radius] are
  /// strictly `Radius.zero`.
  static bool hasSharpCornersOnEdge(
    BorderRadius radius,
    AsodyaAccentEdge accentEdge,
  ) {
    switch (accentEdge) {
      case AsodyaAccentEdge.top:
        return radius.topLeft == Radius.zero && radius.topRight == Radius.zero;
      case AsodyaAccentEdge.bottom:
        return radius.bottomLeft == Radius.zero &&
            radius.bottomRight == Radius.zero;
      case AsodyaAccentEdge.left:
        return radius.topLeft == Radius.zero &&
            radius.bottomLeft == Radius.zero;
      case AsodyaAccentEdge.right:
        return radius.topRight == Radius.zero &&
            radius.bottomRight == Radius.zero;
    }
  }
}
