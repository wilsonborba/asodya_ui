import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_motion_theme.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icons.dart';
import 'asodya_shell_view_models.dart';

/// Annotations-pattern horizontal filter chip bar with optional trailing sort
/// selector and list/grid view mode toggle.
class AsodyaFilterBar<T> extends StatelessWidget {
  const AsodyaFilterBar({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.sortControl,
    this.isGridView,
    this.onToggleViewMode,
    this.listTooltip = 'List view',
    this.gridTooltip = 'Grid view',
  });

  static const Key viewListKey = ValueKey<String>('asodya_filter_bar_list');
  static const Key viewGridKey = ValueKey<String>('asodya_filter_bar_grid');

  static Key optionKey(Object? value) =>
      ValueKey<String>('asodya_filter_bar_option_$value');

  final List<AsodyaFilterOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final Widget? sortControl;
  final bool? isGridView;
  final ValueChanged<bool>? onToggleViewMode;
  final String listTooltip;
  final String gridTooltip;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;

    final Widget pills = Wrap(
      spacing: AsodyaSpacing.sm,
      runSpacing: AsodyaSpacing.sm,
      children: <Widget>[
        for (final AsodyaFilterOption<T> option in options)
          _FilterPill(
            key: AsodyaFilterBar.optionKey(option.value),
            label: option.count != null
                ? '${option.label} (${option.count})'
                : option.label,
            selected: option.value == selectedValue,
            onPressed: () => onSelected(option.value),
          ),
      ],
    );

    final bool hasViewToggle = isGridView != null && onToggleViewMode != null;
    final bool hasTrailing = sortControl != null || hasViewToggle;

    final Widget? controls = !hasTrailing
        ? null
        : Wrap(
            spacing: AsodyaSpacing.sm,
            runSpacing: AsodyaSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (sortControl != null) sortControl!,
              if (hasViewToggle)
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceL1,
                    borderRadius: AsodyaRadius.controlBorder,
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _ViewToggleButton(
                        key: AsodyaFilterBar.viewListKey,
                        icon: AsodyaIcons.document,
                        tooltip: listTooltip,
                        selected: !isGridView!,
                        onTap: () => onToggleViewMode!(false),
                      ),
                      Container(width: 1, height: 22, color: colors.border),
                      _ViewToggleButton(
                        key: AsodyaFilterBar.viewGridKey,
                        icon: AsodyaIcons.dashboard,
                        tooltip: gridTooltip,
                        selected: isGridView!,
                        onTap: () => onToggleViewMode!(true),
                      ),
                    ],
                  ),
                ),
            ],
          );

    if (controls == null) {
      return pills;
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        if (width >= 680) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(child: pills),
              const SizedBox(width: AsodyaSpacing.md),
              controls,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            pills,
            const SizedBox(height: AsodyaSpacing.sm),
            controls,
          ],
        );
      },
    );
  }
}

class _FilterPill extends StatefulWidget {
  const _FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_FilterPill> createState() => _FilterPillState();
}

class _FilterPillState extends State<_FilterPill> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens colors = ext.colors;
    final AsodyaMotionTheme motion = ext.motion;

    final Color fill = widget.selected
        ? colors.brandPurple.withValues(alpha: 0.14)
        : (_hovered ? colors.surfaceL2 : colors.surfaceL1);
    final Color border = _focused
        ? colors.focusRing
        : (widget.selected ? colors.brandPurple : colors.border);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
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
            duration: motion.effectiveFast,
            curve: motion.standardCurve,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: AsodyaRadius.controlBorder,
              border: Border.all(
                color: border,
                width: _focused ? 1.5 : 1.0,
              ),
            ),
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: widget.selected
                        ? colors.brandPurple
                        : colors.inkPrimary,
                    fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  const _ViewToggleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final dynamic icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(7),
          color: selected
              ? colors.brandPurple.withValues(alpha: 0.14)
              : Colors.transparent,
          child: AsodyaIcon(
            icon,
            size: 16,
            color: selected ? colors.brandPurple : colors.inkMuted,
          ),
        ),
      ),
    );
  }
}
