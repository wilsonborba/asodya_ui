import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Supported Asodya v3 button styles.
enum AsodyaButtonVariant {
  primary,
  secondary,
  ghost,
  danger,
  limeConfirm,
}

/// Supported Asodya v3 button sizes.
enum AsodyaButtonSize {
  small,
  medium,
  large,
}

/// Canonical Asodya v3 button supporting `primary`, `secondary`, `ghost`,
/// `danger`, and `limeConfirm` variants, ergonomic keyboard focus ring
/// (`F11`), intrinsic proportions (`AS3.RULE.01`), and `0px` straight corners
/// on any colored accent edge (`AS3.RULE.02`).
class AsodyaButton extends StatefulWidget {
  const AsodyaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AsodyaButtonVariant.primary,
    this.size = AsodyaButtonSize.medium,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = false,
    this.accentEdge,
    this.accentColor,
    this.accentThickness = AsodyaRadius.accentStripeThickness,
    this.focusNode,
    this.autofocus = false,
    this.tooltip,
    this.semanticLabel,
  });

  static const Key surfaceKey = ValueKey<String>('asodya_button_surface');
  static const Key focusRingKey = ValueKey<String>('asodya_button_focus_ring');
  static const Key accentStripeKey =
      ValueKey<String>('asodya_button_accent_stripe');

  final String label;
  final VoidCallback? onPressed;
  final AsodyaButtonVariant variant;
  final AsodyaButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool loading;

  /// Defaults to `false` to preserve fixed intrinsic proportions
  /// (`AS3.RULE.01`).
  final bool expand;

  final AsodyaAccentEdge? accentEdge;
  final Color? accentColor;
  final double accentThickness;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? tooltip;
  final String? semanticLabel;

  @override
  State<AsodyaButton> createState() => _AsodyaButtonState();
}

class _ButtonColors {
  const _ButtonColors({
    required this.restBg,
    required this.hoverBg,
    required this.pressedBg,
    required this.foreground,
    required this.border,
    required this.defaultAccent,
  });

  final Color restBg;
  final Color hoverBg;
  final Color pressedBg;
  final Color foreground;
  final Color border;
  final Color defaultAccent;
}

class _AsodyaButtonState extends State<AsodyaButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _isInteractive => widget.onPressed != null && !widget.loading;

  _ButtonColors _resolveColors(AsodyaColorTokens tokens) {
    switch (widget.variant) {
      case AsodyaButtonVariant.primary:
        return _ButtonColors(
          restBg: tokens.brandPurple,
          hoverBg: tokens.brandPurpleHover,
          pressedBg: tokens.brandPurpleHover,
          foreground: tokens.onBrandPurple,
          border: Colors.transparent,
          defaultAccent: tokens.brandCyan,
        );
      case AsodyaButtonVariant.secondary:
        return _ButtonColors(
          restBg: tokens.brightness == Brightness.dark
              ? tokens.surfaceL2
              : tokens.surfaceL1,
          hoverBg: tokens.brightness == Brightness.dark
              ? tokens.surfaceL2Hover
              : tokens.surfaceL2,
          pressedBg: tokens.surfaceL2Hover,
          foreground: tokens.inkPrimary,
          border: tokens.border,
          defaultAccent: tokens.brandPurple,
        );
      case AsodyaButtonVariant.ghost:
        return _ButtonColors(
          restBg: Colors.transparent,
          hoverBg: tokens.surfaceL2,
          pressedBg: tokens.surfaceL2Hover,
          foreground: tokens.inkPrimary,
          border: Colors.transparent,
          defaultAccent: tokens.brandPurple,
        );
      case AsodyaButtonVariant.danger:
        return _ButtonColors(
          restBg: AsodyaColors.dangerSolid,
          hoverBg: AsodyaColors.dangerSolidHover,
          pressedBg: AsodyaColors.dangerSolidHover,
          foreground: AsodyaColors.ceramicWhite,
          border: Colors.transparent,
          defaultAccent: tokens.semantic.danger.accent,
        );
      case AsodyaButtonVariant.limeConfirm:
        return _ButtonColors(
          restBg: tokens.brandGreen,
          hoverBg: tokens.brandGreenHover,
          pressedBg: tokens.brandGreenHover,
          foreground: tokens.onBrandGreen,
          border: Colors.transparent,
          defaultAccent: tokens.brandGreenHover,
        );
    }
  }

  EdgeInsets _resolvePadding() {
    final EdgeInsets base;
    switch (widget.size) {
      case AsodyaButtonSize.small:
        base = AsodyaSpacing.buttonPaddingSmall;
      case AsodyaButtonSize.medium:
        base = AsodyaSpacing.buttonPaddingMedium;
      case AsodyaButtonSize.large:
        base = AsodyaSpacing.buttonPaddingLarge;
    }
    if (widget.accentEdge == null) {
      return base;
    }
    switch (widget.accentEdge!) {
      case AsodyaAccentEdge.top:
        return base.copyWith(top: base.top + widget.accentThickness);
      case AsodyaAccentEdge.bottom:
        return base.copyWith(bottom: base.bottom + widget.accentThickness);
      case AsodyaAccentEdge.left:
        return base.copyWith(left: base.left + widget.accentThickness);
      case AsodyaAccentEdge.right:
        return base.copyWith(right: base.right + widget.accentThickness);
    }
  }

  double _fontSize() {
    switch (widget.size) {
      case AsodyaButtonSize.small:
        return 13;
      case AsodyaButtonSize.medium:
        return 14;
      case AsodyaButtonSize.large:
        return 15;
    }
  }

  double _iconSize() {
    switch (widget.size) {
      case AsodyaButtonSize.small:
        return 14;
      case AsodyaButtonSize.medium:
        return 16;
      case AsodyaButtonSize.large:
        return 18;
    }
  }

  Widget _buildAccentStripe(Color color) {
    switch (widget.accentEdge!) {
      case AsodyaAccentEdge.top:
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.accentThickness,
          child: ColoredBox(key: AsodyaButton.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.bottom:
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: widget.accentThickness,
          child: ColoredBox(key: AsodyaButton.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.left:
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaButton.accentStripeKey, color: color),
        );
      case AsodyaAccentEdge.right:
        return Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: widget.accentThickness,
          child: ColoredBox(key: AsodyaButton.accentStripeKey, color: color),
        );
    }
  }

  void _handleActivate() {
    if (_isInteractive) {
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;
    final _ButtonColors palette = _resolveColors(tokens);

    final BorderRadius resolvedRadius = AsodyaRadius.forAccentEdge(
      widget.accentEdge,
      baseRadius: AsodyaRadius.control,
    );
    final BorderRadius focusRingRadius = AsodyaRadius.forAccentEdge(
      widget.accentEdge,
      baseRadius: AsodyaRadius.control + 2,
    );

    final Color effectiveBg = !_isInteractive
        ? palette.restBg
        : (_pressed
            ? palette.pressedBg
            : (_hovered ? palette.hoverBg : palette.restBg));
    final Color resolvedAccent = widget.accentColor ?? palette.defaultAccent;
    final double iconSize = _iconSize();

    final TextStyle labelStyle =
        (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
      fontSize: _fontSize(),
      fontWeight: FontWeight.w600,
      color: palette.foreground,
      height: 1.2,
    );

    final Widget row = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.loading) ...<Widget>[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(palette.foreground),
            ),
          ),
          const SizedBox(width: AsodyaSpacing.sm),
        ] else if (widget.leading != null) ...<Widget>[
          IconTheme(
            data: IconThemeData(size: iconSize, color: palette.foreground),
            child: widget.leading!,
          ),
          const SizedBox(width: AsodyaSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
        if (!widget.loading && widget.trailing != null) ...<Widget>[
          const SizedBox(width: AsodyaSpacing.sm),
          IconTheme(
            data: IconThemeData(size: iconSize, color: palette.foreground),
            child: widget.trailing!,
          ),
        ],
      ],
    );

    final Widget paddedContent = Padding(
      padding: _resolvePadding(),
      child: row,
    );

    Widget surface = AnimatedContainer(
      key: AsodyaButton.surfaceKey,
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: resolvedRadius,
        border: palette.border == Colors.transparent
            ? null
            : Border.all(color: palette.border),
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: widget.accentEdge == null
            ? paddedContent
            : Stack(
                children: <Widget>[
                  paddedContent,
                  _buildAccentStripe(resolvedAccent),
                ],
              ),
      ),
    );

    if (widget.onPressed == null && !widget.loading) {
      surface = Opacity(opacity: 0.48, child: surface);
    }

    // Ergonomic keyboard focus ring without layout shift or blur clutter (F11).
    Widget framed = AnimatedContainer(
      key: AsodyaButton.focusRingKey,
      duration: motion.effectiveFast,
      curve: motion.standardCurve,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: focusRingRadius,
        border: Border.all(
          color: _focused ? tokens.focusRing : Colors.transparent,
          width: 2,
        ),
      ),
      child: surface,
    );

    framed = FocusableActionDetector(
      enabled: _isInteractive,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor:
          _isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowHoverHighlight: (bool value) {
        if (_hovered != value) {
          setState(() => _hovered = value);
        }
      },
      onShowFocusHighlight: (bool value) {
        if (_focused != value) {
          setState(() => _focused = value);
        }
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent _) {
            _handleActivate();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isInteractive ? _handleActivate : null,
        onTapDown:
            _isInteractive ? (_) => setState(() => _pressed = true) : null,
        onTapUp:
            _isInteractive ? (_) => setState(() => _pressed = false) : null,
        onTapCancel:
            _isInteractive ? () => setState(() => _pressed = false) : null,
        child: framed,
      ),
    );

    if (widget.tooltip != null) {
      framed = Tooltip(
        message: widget.tooltip!,
        child: framed,
      );
    }

    return Semantics(
      button: true,
      enabled: _isInteractive,
      label: widget.semanticLabel ?? widget.label,
      child: framed,
    );
  }
}
