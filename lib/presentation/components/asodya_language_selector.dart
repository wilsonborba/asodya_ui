import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icons.dart';

/// Language choice descriptor for [AsodyaLanguageSelector].
class AsodyaLanguageOption {
  const AsodyaLanguageOption({
    required this.code,
    required this.nativeLabel,
    this.shortCode,
  });

  /// Canonical lowercase ISO 639-1 language code (`en`, `pt`, `th`).
  final String code;

  /// Native display label rendered inside the language popover.
  final String nativeLabel;

  /// Optional 2-letter uppercase short code shown on the compact trigger.
  final String? shortCode;

  /// Uppercase short code defaulting to `code.toUpperCase()`.
  String get resolvedShortCode => (shortCode ?? code).toUpperCase();

  /// Canonical Asodya 3-language catalog (`EN`, `PT`, `TH`).
  static const List<AsodyaLanguageOption> defaults = <AsodyaLanguageOption>[
    AsodyaLanguageOption(
      code: 'en',
      nativeLabel: 'English (EN)',
      shortCode: 'EN',
    ),
    AsodyaLanguageOption(
      code: 'pt',
      nativeLabel: 'Portugues (PT)',
      shortCode: 'PT',
    ),
    AsodyaLanguageOption(
      code: 'th',
      nativeLabel: '\u0E44\u0E17\u0E22 (TH)',
      shortCode: 'TH',
    ),
  ];
}

/// Dedicated Language selector (`AS3.CHROME.CONTROLS.01`).
///
/// Strictly ONE job: language selection. Never combines Light/Dark theme
/// switching inside a single button or menu:
/// - Default constructor renders a crisp bordered top-bar trigger (`Globe + ISO + chevronDown`)
///   that opens a clean `8px`-radius L1 popover (`44px` rows, checkmark, `Esc` or outside tap to close).
/// - [AsodyaLanguageSelector.segmented] renders a labeled horizontal pill bar
///   (`EN | PT | TH`, `44px` height) for mobile slide drawers.
class AsodyaLanguageSelector extends StatefulWidget {
  const AsodyaLanguageSelector({
    super.key,
    required this.activeLanguageCode,
    required this.onSelected,
    this.options = AsodyaLanguageOption.defaults,
    this.tooltip = 'Change language',
    this.height = 44.0,
  })  : _segmented = false,
        sectionLabel = 'Language';

  const AsodyaLanguageSelector.segmented({
    super.key,
    required this.activeLanguageCode,
    required this.onSelected,
    this.options = AsodyaLanguageOption.defaults,
    this.tooltip = 'Change language',
    this.sectionLabel = 'Language',
  })  : _segmented = true,
        height = 44.0;

  static const Key buttonKey = ValueKey<String>('asodya_language_button');
  static const Key popoverKey = ValueKey<String>('asodya_language_popover');
  static const Key barrierKey = ValueKey<String>('asodya_language_barrier');
  static const Key segmentedBarKey =
      ValueKey<String>('asodya_language_segmented_bar');

  static Key optionKey(String code) =>
      ValueKey<String>('asodya_language_option_${code.toLowerCase()}');

  static Key segmentKey(String code) =>
      ValueKey<String>('asodya_language_segment_${code.toLowerCase()}');

  final String activeLanguageCode;
  final ValueChanged<String> onSelected;
  final List<AsodyaLanguageOption> options;
  final String tooltip;
  final double height;
  final String sectionLabel;
  final bool _segmented;

  @override
  State<AsodyaLanguageSelector> createState() => _AsodyaLanguageSelectorState();
}

class _AsodyaLanguageSelectorState extends State<AsodyaLanguageSelector> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final FocusNode _popoverFocusNode = FocusNode();
  bool _hovered = false;
  bool _focused = false;

  @override
  void dispose() {
    _popoverFocusNode.dispose();
    super.dispose();
  }

  AsodyaLanguageOption _resolveActiveOption() {
    final String normalized = widget.activeLanguageCode.trim().toLowerCase();
    for (final AsodyaLanguageOption opt in widget.options) {
      if (opt.code.toLowerCase() == normalized) {
        return opt;
      }
    }
    if (widget.options.isNotEmpty) {
      return widget.options.first;
    }
    return AsodyaLanguageOption.defaults.first;
  }

  void _togglePopover() {
    if (_overlayController.isShowing) {
      _closePopover();
    } else {
      _overlayController.show();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _overlayController.isShowing) {
          _popoverFocusNode.requestFocus();
        }
      });
    }
  }

  void _closePopover() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
  }

  void _selectOption(AsodyaLanguageOption opt) {
    _closePopover();
    widget.onSelected(opt.code);
  }

  @override
  Widget build(BuildContext context) {
    if (widget._segmented) {
      return _buildSegmentedDrawerControl(context);
    }

    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AsodyaLanguageOption activeOption = _resolveActiveOption();

    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: (BuildContext overlayContext) {
        return _buildPopoverOverlay(overlayContext, ext, activeOption);
      },
      child: CompositedTransformTarget(
        link: _layerLink,
        child: Tooltip(
          message: widget.tooltip,
          child: Semantics(
            button: true,
            label: '${widget.tooltip}: ${activeOption.nativeLabel}',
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
                    _togglePopover();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePopover,
                child: AnimatedContainer(
                  key: AsodyaLanguageSelector.buttonKey,
                  duration: ext.motion.effectiveFast,
                  curve: ext.motion.standardCurve,
                  height: widget.height,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AsodyaSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: _hovered || _overlayController.isShowing
                        ? tokens.surfaceL2
                        : tokens.surfaceL1,
                    borderRadius: AsodyaRadius.controlBorder,
                    border: Border.all(
                      color: _focused ? tokens.focusRing : tokens.border,
                      width: _focused ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AsodyaIcon(
                        AsodyaIcons.globe,
                        size: 16,
                        color: tokens.inkPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        activeOption.resolvedShortCode,
                        maxLines: 1,
                        softWrap: false,
                        style: textTheme.labelLarge?.copyWith(
                          color: tokens.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AsodyaIcon(
                        _overlayController.isShowing
                            ? AsodyaIcons.chevronUp
                            : AsodyaIcons.chevronDown,
                        size: 13,
                        color: tokens.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPopoverOverlay(
    BuildContext context,
    AsodyaThemeExtension ext,
    AsodyaLanguageOption activeOption,
  ) {
    final AsodyaColorTokens tokens = ext.colors;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): _closePopover,
      },
      child: Focus(
        focusNode: _popoverFocusNode,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                key: AsodyaLanguageSelector.barrierKey,
                behavior: HitTestBehavior.translucent,
                onTap: _closePopover,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 6),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 188,
                    maxWidth: 232,
                  ),
                  child: Container(
                    key: AsodyaLanguageSelector.popoverKey,
                    padding: const EdgeInsets.symmetric(
                      vertical: AsodyaSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surfaceL1,
                      borderRadius: AsodyaRadius.controlBorder,
                      border: Border.all(color: tokens.border),
                      boxShadow: ext.isDark
                          ? null
                          : <BoxShadow>[
                              BoxShadow(
                                color: AsodyaColors.obsidianBlack
                                    .withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final AsodyaLanguageOption opt in widget.options)
                          _LanguagePopoverRow(
                            key: AsodyaLanguageSelector.optionKey(opt.code),
                            option: opt,
                            selected: opt.code.toLowerCase() ==
                                activeOption.code.toLowerCase(),
                            onTap: () => _selectOption(opt),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedDrawerControl(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AsodyaLanguageOption activeOption = _resolveActiveOption();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.sectionLabel,
          style: textTheme.labelMedium?.copyWith(
            color: tokens.inkMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AsodyaSpacing.xs),
        Container(
          key: AsodyaLanguageSelector.segmentedBarKey,
          height: 44.0,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: tokens.surfaceL2,
            borderRadius: AsodyaRadius.controlBorder,
            border: Border.all(color: tokens.border),
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < widget.options.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 3),
                Expanded(
                  child: _LanguageSegmentButton(
                    key: AsodyaLanguageSelector.segmentKey(
                      widget.options[i].code,
                    ),
                    option: widget.options[i],
                    selected: widget.options[i].code.toLowerCase() ==
                        activeOption.code.toLowerCase(),
                    onTap: () => widget.onSelected(widget.options[i].code),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguagePopoverRow extends StatefulWidget {
  const _LanguagePopoverRow({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AsodyaLanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_LanguagePopoverRow> createState() => _LanguagePopoverRowState();
}

class _LanguagePopoverRowState extends State<_LanguagePopoverRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.option.nativeLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            height: 44.0,
            padding: const EdgeInsets.symmetric(horizontal: AsodyaSpacing.md),
            color: _hovered
                ? tokens.surfaceL2
                : (widget.selected
                    ? tokens.brandPurple.withValues(alpha: 0.08)
                    : Colors.transparent),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.option.nativeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: tokens.inkPrimary,
                      fontWeight:
                          widget.selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (widget.selected) ...<Widget>[
                  const SizedBox(width: AsodyaSpacing.sm),
                  AsodyaIcon(
                    AsodyaIcons.check,
                    size: 16,
                    color: ext.isDark ? tokens.brandGreen : tokens.brandPurple,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSegmentButton extends StatefulWidget {
  const _LanguageSegmentButton({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AsodyaLanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_LanguageSegmentButton> createState() => _LanguageSegmentButtonState();
}

class _LanguageSegmentButtonState extends State<_LanguageSegmentButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final Color activeBorder = ext.isDark
        ? tokens.brandGreen.withValues(alpha: 0.45)
        : tokens.brandPurple.withValues(alpha: 0.45);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.option.nativeLabel,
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
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: ext.motion.effectiveFast,
            curve: ext.motion.standardCurve,
            height: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.selected
                  ? tokens.surfaceL1
                  : (_hovered
                      ? tokens.surfaceL1.withValues(alpha: 0.5)
                      : Colors.transparent),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: _focused
                    ? tokens.focusRing
                    : (widget.selected ? activeBorder : Colors.transparent),
                width: _focused ? 1.5 : 1,
              ),
            ),
            child: Text(
              widget.option.resolvedShortCode,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: widget.selected || _hovered
                        ? tokens.inkPrimary
                        : tokens.inkMuted,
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
