import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import 'asodya_button.dart';

/// Annotations-pattern pagination bar with item range summary and page controls
/// (`Previous`, numbered page buttons, `Next`). Zero-based [page].
class AsodyaPaginationBar extends StatelessWidget {
  const AsodyaPaginationBar({
    super.key,
    required this.page,
    required this.totalPages,
    required this.summaryText,
    required this.onPageChanged,
    this.previousLabel = 'Previous',
    this.nextLabel = 'Next',
  });

  static const Key containerKey = ValueKey<String>('asodya_pagination_bar');
  static const Key summaryKey = ValueKey<String>('asodya_pagination_summary');
  static const Key previousButtonKey =
      ValueKey<String>('asodya_pagination_previous');
  static const Key nextButtonKey = ValueKey<String>('asodya_pagination_next');

  static Key pageButtonKey(int oneBasedPage) =>
      ValueKey<String>('asodya_pagination_page_$oneBasedPage');

  /// Zero-based current page index.
  final int page;

  /// Total number of pages (`>= 1`).
  final int totalPages;

  /// Summary label such as `Showing 1-10 of 24`.
  final String summaryText;

  /// Invoked with the selected zero-based page index.
  final ValueChanged<int> onPageChanged;

  final String previousLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int safeTotal = totalPages < 1 ? 1 : totalPages;
    final int safePage = page.clamp(0, safeTotal - 1);

    final Widget summary = Text(
      summaryText,
      key: AsodyaPaginationBar.summaryKey,
      style: textTheme.bodySmall?.copyWith(color: colors.inkMuted),
    );

    final Widget controls = Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        AsodyaButton(
          key: AsodyaPaginationBar.previousButtonKey,
          label: previousLabel,
          size: AsodyaButtonSize.small,
          variant: AsodyaButtonVariant.secondary,
          onPressed: safePage > 0 ? () => onPageChanged(safePage - 1) : null,
        ),
        for (int i = 0; i < safeTotal; i++)
          _PageNumberPill(
            key: AsodyaPaginationBar.pageButtonKey(i + 1),
            number: i + 1,
            selected: i == safePage,
            onPressed: () => onPageChanged(i),
          ),
        AsodyaButton(
          key: AsodyaPaginationBar.nextButtonKey,
          label: nextLabel,
          size: AsodyaButtonSize.small,
          variant: AsodyaButtonVariant.secondary,
          onPressed: safePage + 1 < safeTotal
              ? () => onPageChanged(safePage + 1)
              : null,
        ),
      ],
    );

    return Container(
      key: AsodyaPaginationBar.containerKey,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceL1,
        borderRadius: AsodyaRadius.cardBorder,
        border: Border.all(color: colors.border),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          if (width >= 560) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(child: summary),
                const SizedBox(width: AsodyaSpacing.md),
                controls,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              summary,
              const SizedBox(height: AsodyaSpacing.sm),
              controls,
            ],
          );
        },
      ),
    );
  }
}

class _PageNumberPill extends StatelessWidget {
  const _PageNumberPill({
    super.key,
    required this.number,
    required this.selected,
    required this.onPressed,
  });

  final int number;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    return Material(
      color: selected
          ? colors.brandPurple.withValues(alpha: 0.14)
          : colors.surfaceL1,
      shape: RoundedRectangleBorder(
        borderRadius: AsodyaRadius.controlBorder,
        side: BorderSide(
          color: selected ? colors.brandPurple : colors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            '$number',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? colors.brandPurple : colors.inkPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}
