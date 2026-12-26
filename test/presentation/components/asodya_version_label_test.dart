import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsodyaVersionLabel (Rule 29)', () {
    test('formats canonical single-line ICT version label exactly', () {
      final DateTime deployed = DateTime.parse('2026-12-15T18:40:28+07:00');
      expect(
        formatAsodyaVersionLabel(version: '0.3.0', deployedAt: deployed),
        'v0.3.0 \u00B7 2026-12-15 18:40:28 ICT',
      );
      expect(
        formatAsodyaVersionLabel(version: 'v0.3.0', deployedAt: deployed),
        'v0.3.0 \u00B7 2026-12-15 18:40:28 ICT',
      );
    });

    test('converts UTC instant to ICT across midnight rollover accurately', () {
      final DateTime utcInstant = DateTime.utc(2026, 12, 15, 18, 30, 5);
      expect(
        formatAsodyaVersionLabel(version: '1.2.4', deployedAt: utcInstant),
        'v1.2.4 \u00B7 2026-12-16 01:30:05 ICT',
      );
    });

    test('rejects forbidden prefixes, empty values, and line breaks', () {
      final DateTime now = DateTime.utc(2026, 12, 15, 11, 40, 28);
      for (final String bad in const <String>[
        '',
        '   ',
        'v',
        'Release 0.3.0',
        'Version 0.3.0',
        'Deploy 0.3.0',
        'Deployed 0.3.0',
        'Updated 0.3.0',
        'Build 0.3.0',
        '0.3.0\n2026-12-15',
      ]) {
        expect(
          () => formatAsodyaVersionLabel(version: bad, deployedAt: now),
          throwsArgumentError,
          reason: 'Expected ArgumentError for "$bad"',
        );
      }
    });

    testWidgets('renders strictly one single line with separate machine fields',
        (
      WidgetTester tester,
    ) async {
      final AsodyaVersionLabel widget = AsodyaVersionLabel.fromIso(
        version: '0.3.0',
        deployedAtIso: '2026-12-15T18:40:28+07:00',
      );

      expect(widget.version, '0.3.0');
      expect(
        widget.deployedAt.toUtc(),
        DateTime.utc(2026, 12, 15, 11, 40, 28),
      );
      expect(widget.formattedText, 'v0.3.0 \u00B7 2026-12-15 18:40:28 ICT');

      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(),
          home: Scaffold(
            body: Center(child: widget),
          ),
        ),
      );

      const String expected = 'v0.3.0 \u00B7 2026-12-15 18:40:28 ICT';
      final Text rendered = tester.widget<Text>(find.text(expected));
      expect(rendered.maxLines, 1);
      expect(rendered.softWrap, isFalse);
      expect(rendered.overflow, TextOverflow.ellipsis);
      expect(rendered.style?.fontFamily, AsodyaTypography.monoFontFamily);
      expect(rendered.data!.contains('\n'), isFalse);
    });
  });
}
