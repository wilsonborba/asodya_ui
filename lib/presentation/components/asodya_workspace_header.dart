import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';
import 'asodya_badge.dart';

/// Annotations-pattern section header displaying a page title, optional count
/// badge, optional muted subtitle, right-aligned responsive actions, and an
/// optional toolbar slot underneath.
class AsodyaWorkspaceHeader extends StatelessWidget {
  const AsodyaWorkspaceHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.countLabel,
    this.countTone = AsodyaBadgeTone.neutral,
    this.actions = const <Widget>[],
    this.toolbar,
    this.bottomSpacing = AsodyaSpacing.lg,
  });

  static const Key titleKey = ValueKey<String>('asodya_workspace_header_title');
  static const Key countBadgeKey =
      ValueKey<String>('asodya_workspace_header_count');

  final String title;
  final String? subtitle;
  final String? countLabel;
  final AsodyaBadgeTone countTone;
  final List<Widget> actions;
  final Widget? toolbar;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AsodyaSpacing.lg,
          runSpacing: AsodyaSpacing.md,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Wrap(
                    spacing: AsodyaSpacing.sm,
                    runSpacing: AsodyaSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          key: AsodyaWorkspaceHeader.titleKey,
                          style: textTheme.headlineMedium?.copyWith(
                            color: colors.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (countLabel != null && countLabel!.isNotEmpty)
                        AsodyaBadge(
                          key: AsodyaWorkspaceHeader.countBadgeKey,
                          label: countLabel!,
                          tone: countTone,
                        ),
                    ],
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AsodyaSpacing.xs),
                    Text(
                      subtitle!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actions.isNotEmpty)
              Wrap(
                spacing: AsodyaSpacing.sm,
                runSpacing: AsodyaSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
          ],
        ),
        if (toolbar != null) ...<Widget>[
          const SizedBox(height: AsodyaSpacing.lg),
          toolbar!,
        ],
        if (bottomSpacing > 0) SizedBox(height: bottomSpacing),
      ],
    );
  }
}
