import 'package:flutter/material.dart';

import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme_extension.dart';

/// Compact status card pinned near the bottom of an [AsodyaWorkspaceShell]
/// sidebar, derived from Annotations' cloud sync status block.
class AsodyaSidebarStatusCard extends StatelessWidget {
  const AsodyaSidebarStatusCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.tone = AsodyaSemanticTone.success,
    this.trailing,
    this.onTap,
  });

  static const Key containerKey =
      ValueKey<String>('asodya_sidebar_status_card');
  static const Key dotKey = ValueKey<String>('asodya_sidebar_status_dot');

  final String title;
  final String subtitle;
  final AsodyaSemanticTone tone;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AsodyaColorTokens colors = AsodyaThemeExtension.of(context).colors;
    final AsodyaSemanticColorSet toneColors = colors.semantic.forTone(tone);
    final TextTheme textTheme = Theme.of(context).textTheme;

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      key: AsodyaSidebarStatusCard.dotKey,
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: toneColors.accent,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: colors.inkMuted),
                ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AsodyaSpacing.xs),
            trailing!,
          ],
        ],
      ),
    );

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AsodyaRadius.controlBorder,
          child: content,
        ),
      );
    }

    return Container(
      key: AsodyaSidebarStatusCard.containerKey,
      decoration: BoxDecoration(
        color: colors.surfaceL2,
        borderRadius: AsodyaRadius.controlBorder,
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
