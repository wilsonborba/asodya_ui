import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icons.dart';

/// Annotations-pattern workspace search input with leading search icon,
/// conditional clear button, focus ring highlight, and optional shortcut badge.
class AsodyaWorkspaceSearchField extends StatefulWidget {
  const AsodyaWorkspaceSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = 'Search...',
    this.shortcutBadge,
    this.maxWidth = 480.0,
    this.clearTooltip = 'Clear search',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  static const Key inputKey =
      ValueKey<String>('asodya_workspace_search_input');
  static const Key clearButtonKey =
      ValueKey<String>('asodya_workspace_search_clear');
  static const Key shortcutBadgeKey =
      ValueKey<String>('asodya_workspace_search_shortcut');

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final String? shortcutBadge;
  final double? maxWidth;
  final String clearTooltip;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  @override
  State<AsodyaWorkspaceSearchField> createState() =>
      _AsodyaWorkspaceSearchFieldState();
}

class _AsodyaWorkspaceSearchFieldState
    extends State<AsodyaWorkspaceSearchField> {
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? (_internalController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(AsodyaWorkspaceSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)
          ?.removeListener(_onTextChanged);
      _effectiveController.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_onTextChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasText = _effectiveController.text.isNotEmpty;

    Widget? suffixIcon;
    if (hasText) {
      suffixIcon = IconButton(
        key: AsodyaWorkspaceSearchField.clearButtonKey,
        tooltip: widget.clearTooltip,
        onPressed: _handleClear,
        icon: AsodyaIcon(
          AsodyaIcons.close,
          size: 15,
          color: colors.inkMuted,
        ),
      );
    } else if (widget.shortcutBadge != null &&
        widget.shortcutBadge!.trim().isNotEmpty) {
      suffixIcon = Padding(
        padding: const EdgeInsets.only(right: AsodyaSpacing.sm),
        child: UnconstrainedBox(
          child: Container(
            key: AsodyaWorkspaceSearchField.shortcutBadgeKey,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.surfaceL1,
              borderRadius: AsodyaRadius.tagBorder,
              border: Border.all(color: colors.border),
            ),
            child: Text(
              widget.shortcutBadge!,
              style: textTheme.labelSmall?.copyWith(color: colors.inkMuted),
            ),
          ),
        ),
      );
    }

    final Widget field = TextField(
      key: AsodyaWorkspaceSearchField.inputKey,
      controller: _effectiveController,
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: textTheme.bodyMedium?.copyWith(color: colors.inkPrimary),
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hintText,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
        filled: true,
        fillColor: colors.surfaceL2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: AsodyaIcon(
            AsodyaIcons.search,
            size: 16,
            color: colors.inkMuted,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AsodyaRadius.controlBorder,
          borderSide: BorderSide(color: colors.focusRing, width: 1.5),
        ),
      ),
    );

    if (widget.maxWidth == null) {
      return field;
    }
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth!),
      child: field,
    );
  }
}
