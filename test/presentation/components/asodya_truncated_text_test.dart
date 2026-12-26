import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaTruncatedText', () {
    testWidgets('attaches accessible Tooltip when text overflows single line', (
      WidgetTester tester,
    ) async {
      const String longTitle =
          'Quarterly cross-platform engineering release governance checklist';

      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(),
          home: const Scaffold(
            body: SizedBox(
              width: 90,
              child: AsodyaTruncatedText(longTitle),
            ),
          ),
        ),
      );

      final Text textWidget = tester.widget<Text>(find.text(longTitle));
      expect(textWidget.maxLines, 1);
      expect(textWidget.softWrap, isFalse);
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.semanticsLabel, longTitle);

      final Tooltip tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, longTitle);
    });

    testWidgets('omits Tooltip when text fits cleanly without overflow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.light(),
          home: const Scaffold(
            body: SizedBox(
              width: 400,
              child: AsodyaTruncatedText('Tasks'),
            ),
          ),
        ),
      );

      expect(find.text('Tasks'), findsOneWidget);
      expect(find.byType(Tooltip), findsNothing);
    });

    testWidgets('shows custom tooltip when alwaysShowTooltip is true', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(),
          home: const Scaffold(
            body: SizedBox(
              width: 400,
              child: AsodyaTruncatedText(
                'Tasks',
                alwaysShowTooltip: true,
                tooltipMessage: 'Workspace Tasks',
              ),
            ),
          ),
        ),
      );

      final Tooltip tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, 'Workspace Tasks');
    });
  });
}
