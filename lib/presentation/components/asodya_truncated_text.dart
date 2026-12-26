import 'package:flutter/material.dart';

/// Single-line text widget following IBM Carbon truncation rules (`F15`).
///
/// Renders strictly on one line with ellipsis overflow and attaches an
/// accessible [Tooltip] automatically whenever the text exceeds its available
/// width.
class AsodyaTruncatedText extends StatelessWidget {
  const AsodyaTruncatedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.tooltipMessage,
    this.alwaysShowTooltip = false,
    this.waitDuration = const Duration(milliseconds: 350),
    this.semanticLabel,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final String? tooltipMessage;
  final bool alwaysShowTooltip;
  final Duration waitDuration;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final TextStyle effectiveStyle =
        DefaultTextStyle.of(context).style.merge(style);
    final TextDirection textDirection = Directionality.of(context);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        bool isOverflowing = false;
        if (constraints.maxWidth.isFinite) {
          final TextPainter painter = TextPainter(
            text: TextSpan(text: text, style: effectiveStyle),
            maxLines: 1,
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout(maxWidth: constraints.maxWidth);
          isOverflowing = painter.didExceedMaxLines;
          painter.dispose();
        }

        final Widget textWidget = Text(
          text,
          style: effectiveStyle,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          semanticsLabel: semanticLabel ?? text,
        );

        if (isOverflowing || alwaysShowTooltip) {
          return Tooltip(
            message: tooltipMessage ?? text,
            waitDuration: waitDuration,
            child: textWidget,
          );
        }

        return textWidget;
      },
    );
  }
}
