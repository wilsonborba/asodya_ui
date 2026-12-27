import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Cardless open-canvas section implementing `AS3.LAWS.v1` (`UXG.01`,
/// `UXG.02`, `UXT.03`, and `UXA.02` Archetype C).
///
/// Renders [title], optional [lead], optional [trailing], and [child] directly
/// on the open L0 canvas with zero card borders and zero L1 box wrappers.
class AsodyaCanvasSection extends StatelessWidget {
  const AsodyaCanvasSection({
    super.key,
    required this.title,
    this.lead,
    this.trailing,
    required this.child,
    this.showTopDivider = true,
    this.maxWidth = AsodyaSpacing.formMaxWidth,
    this.padding,
    this.headerBottomSpacing = AsodyaSpacing.lg,
    this.headerKey,
  });

  static const Key containerKey =
      ValueKey<String>('asodya_canvas_section_container');
  static const Key topDividerKey =
      ValueKey<String>('asodya_canvas_section_top_divider');
  static const Key titleKey = ValueKey<String>('asodya_canvas_section_title');
  static const Key leadKey = ValueKey<String>('asodya_canvas_section_lead');

  /// Maximum readable line measure for prose leads (`UXT.03` / `UXH.05`).
  static const double maxLeadWidth = 640.0;

  final String title;
  final String? lead;
  final Widget? trailing;
  final Widget child;
  final bool showTopDivider;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final double headerBottomSpacing;
  final Key? headerKey;

  Widget _buildTitleAndLead(
    AsodyaColorTokens tokens,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            key: AsodyaCanvasSection.titleKey,
            style: textTheme.headlineMedium?.copyWith(
              color: tokens.inkPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (lead != null && lead!.isNotEmpty) ...<Widget>[
          const SizedBox(height: AsodyaSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxLeadWidth),
            child: Text(
              lead!,
              key: AsodyaCanvasSection.leadKey,
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.inkMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens tokens = AsodyaThemeExtension.of(context).colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    Widget header = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool isMobile = AsodyaSpacing.isMobile(width);
        final Widget titleAndLead = _buildTitleAndLead(tokens, textTheme);

        if (trailing == null) {
          return titleAndLead;
        }
        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              titleAndLead,
              const SizedBox(height: AsodyaSpacing.md),
              trailing!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: titleAndLead),
            const SizedBox(width: AsodyaSpacing.lg),
            trailing!,
          ],
        );
      },
    );

    if (headerKey != null) {
      header = KeyedSubtree(key: headerKey, child: header);
    }

    Widget content = Column(
      key: AsodyaCanvasSection.containerKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showTopDivider) ...<Widget>[
          Container(
            key: AsodyaCanvasSection.topDividerKey,
            height: 1,
            color: tokens.border,
          ),
          const SizedBox(height: AsodyaSpacing.xxl),
        ],
        header,
        if (headerBottomSpacing > 0) SizedBox(height: headerBottomSpacing),
        child,
      ],
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    if (maxWidth != null && maxWidth!.isFinite) {
      content = Align(
        alignment: Alignment.topLeft,
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: SizedBox(width: double.infinity, child: content),
        ),
      );
    }

    return content;
  }
}
