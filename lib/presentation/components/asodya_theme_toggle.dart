import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icons.dart';
import 'asodya_badge.dart';

/// Dedicated Light/Dark theme switcher (`AS3.CHROME.CONTROLS.01`).
///
/// Enforces the strict one-icon-one-job rule:
/// - Renders ONLY the Sun ([AsodyaIcons.sun] when dark mode is active) or
///   Moon ([AsodyaIcons.moon] when light mode is active) icon.
/// - Never combines language selection inside the theme toggle.
/// - Use [AsodyaThemeToggle.drawerRow] inside mobile slide drawers.
class AsodyaThemeToggle extends StatefulWidget {
  const AsodyaThemeToggle({
    super.key,
    required this.onPressed,
    this.size = 44.0,
    this.tooltip,
  })  : _drawerMode = false,
        lightLabel = 'Light Mode',
        darkLabel = 'Dark Mode';

  const AsodyaThemeToggle.drawerRow({
    super.key,
    required this.onPressed,
    this.lightLabel = 'Light Mode',
    this.darkLabel = 'Dark Mode',
    this.tooltip,
  })  : _drawerMode = true,
        size = 44.0;

  static const Key buttonKey = ValueKey<String>('asodya_theme_toggle_button');
  static const Key drawerRowKey =
      ValueKey<String>('asodya_theme_toggle_drawer_row');

  final VoidCallback onPressed;
  final double size;
  final String? tooltip;
  final String lightLabel;
  final String darkLabel;
  final bool _drawerMode;

  @override
  State<AsodyaThemeToggle> createState() => _AsodyaThemeToggleState();
}

class _AsodyaThemeToggleState extends State<AsodyaThemeToggle> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final bool isDark = ext.isDark;
    final String resolvedTooltip = widget.tooltip ??
        (isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode');

    if (widget._drawerMode) {
      final String rowLabel = isDark ? widget.lightLabel : widget.darkLabel;
      return Semantics(
        button: true,
        label: resolvedTooltip,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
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
                widget.onPressed();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: AnimatedContainer(
              key: AsodyaThemeToggle.drawerRowKey,
              duration: ext.motion.effectiveFast,
              curve: ext.motion.standardCurve,
              constraints: const BoxConstraints(minHeight: 44.0),
              padding: const EdgeInsets.symmetric(
                horizontal: AsodyaSpacing.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: _hovered ? tokens.surfaceL2 : tokens.surfaceL1,
                borderRadius: AsodyaRadius.controlBorder,
                border: Border.all(
                  color: _focused ? tokens.focusRing : tokens.border,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  AsodyaIcon(
                    isDark ? AsodyaIcons.sun : AsodyaIcons.moon,
                    size: 18,
                    color: tokens.inkPrimary,
                  ),
                  const SizedBox(width: AsodyaSpacing.md),
                  Expanded(
                    child: Text(
                      rowLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: tokens.inkPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(width: AsodyaSpacing.sm),
                  AsodyaBadge(
                    label: isDark ? 'Dark' : 'Light',
                    tone: AsodyaBadgeTone.neutral,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Tooltip(
      message: resolvedTooltip,
      child: Semantics(
        button: true,
        label: resolvedTooltip,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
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
                widget.onPressed();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: AnimatedContainer(
              key: AsodyaThemeToggle.buttonKey,
              duration: ext.motion.effectiveFast,
              curve: ext.motion.standardCurve,
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered ? tokens.surfaceL2 : tokens.surfaceL1,
                borderRadius: AsodyaRadius.controlBorder,
                border: Border.all(
                  color: _focused ? tokens.focusRing : tokens.border,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: AsodyaIcon(
                isDark ? AsodyaIcons.sun : AsodyaIcons.moon,
                size: 18,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
