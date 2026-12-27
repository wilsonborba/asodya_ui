import 'dart:math' as math;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _channelLuminance(double value) {
  return value <= 0.03928
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  final double r = _channelLuminance(color.r);
  final double g = _channelLuminance(color.g);
  final double b = _channelLuminance(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final double la = _relativeLuminance(a);
  final double lb = _relativeLuminance(b);
  final double lighter = math.max(la, lb);
  final double darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AsodyaColors 85/10/5 palette and contrast guarantees', () {
    test('dark 85 percent neutral tokens match canonical hex values', () {
      const AsodyaColorTokens dark = AsodyaColors.darkTokens;
      expect(dark.canvas, const Color(0xFF0B0C10));
      expect(dark.surfaceL1, const Color(0xFF14161D));
      expect(dark.surfaceL2, const Color(0xFF1C1F29));
      expect(dark.border, const Color(0xFF2B3040));
      expect(dark.inkPrimary, const Color(0xFFF7F8FA));
      expect(dark.inkMuted, const Color(0xFF9BA3B8));
    });

    test('light 85 percent neutral tokens match canonical hex values', () {
      const AsodyaColorTokens light = AsodyaColors.lightTokens;
      expect(light.canvas, const Color(0xFFF7F8FA));
      expect(light.surfaceL1, const Color(0xFFFFFFFF));
      expect(light.surfaceL2, const Color(0xFFEEF1F6));
      expect(light.border, const Color(0xFFD4DAE8));
      expect(light.inkPrimary, const Color(0xFF0F172A));
      expect(light.inkMuted, const Color(0xFF475569));
    });

    test('brand accents contain only Purple, Green, Cyan, Obsidian, and White',
        () {
      const AsodyaColorTokens dark = AsodyaColors.darkTokens;
      const AsodyaColorTokens light = AsodyaColors.lightTokens;

      expect(dark.brandPurple, const Color(0xFF8C52FF));
      expect(dark.brandPurpleHover, const Color(0xFF9B66FF));
      expect(light.brandPurple, const Color(0xFF7C3AED));

      expect(dark.brandGreen, const Color(0xFF65E800));
      expect(dark.brandGreenHover, const Color(0xFF6EFF00));
      expect(light.brandGreen, const Color(0xFF247A00));
      // Light theme never uses neon green on white surfaces.
      expect(light.brandGreen, isNot(const Color(0xFF65E800)));
      expect(light.brandGreen, isNot(const Color(0xFF6EFF00)));

      expect(dark.brandCyan, const Color(0xFF22D3EE));
      expect(dark.brandCyanHover, const Color(0xFF0EA5E9));
      expect(light.brandCyan, const Color(0xFF0284C7));

      // Orange is strictly forbidden as a brand accent.
      expect(dark.brandAccents, isNot(contains(const Color(0xFFFF9100))));
      expect(dark.brandAccents, isNot(contains(const Color(0xFFD95B00))));
      expect(light.brandAccents, isNot(contains(const Color(0xFFFF9100))));
      expect(light.brandAccents, isNot(contains(const Color(0xFFD95B00))));
    });

    test('orange exists strictly inside semantic warning tokens only', () {
      expect(
        AsodyaColors.darkTokens.semantic.warning.accent,
        const Color(0xFFFF9100),
      );
      expect(
        AsodyaColors.darkTokens.semantic.warning.hoverFill,
        const Color(0xFFFF9100),
      );
      expect(
        AsodyaColors.lightTokens.semantic.warning.accent,
        const Color(0xFFD95B00),
      );
    });

    test('every semantic badge tone meets WCAG AAA (>= 7.0) rest and hover',
        () {
      for (final AsodyaColorTokens tokens in const <AsodyaColorTokens>[
        AsodyaColors.darkTokens,
        AsodyaColors.lightTokens,
      ]) {
        for (final AsodyaSemanticTone tone in AsodyaSemanticTone.values) {
          final AsodyaSemanticColorSet set = tokens.semantic.forTone(tone);
          final double restContrast = _contrastRatio(set.restInk, set.restFill);
          final double hoverContrast =
              _contrastRatio(set.hoverInk, set.hoverFill);
          expect(
            restContrast,
            greaterThanOrEqualTo(7.0),
            reason:
                '${tokens.brightness.name} ${tone.name} rest contrast was $restContrast',
          );
          expect(
            hoverContrast,
            greaterThanOrEqualTo(7.0),
            reason:
                '${tokens.brightness.name} ${tone.name} hover contrast was $hoverContrast',
          );
        }
      }
    });
  });

  group('AsodyaTypography and AsodyaSpacing', () {
    test('typography uses Ubuntu Sans, IBM Plex Sans Thai, Ubuntu Sans Mono',
        () {
      expect(AsodyaTypography.uiFontFamily, 'packages/asodya_ui/Ubuntu Sans');
      expect(
        AsodyaTypography.thaiFontFamily,
        'packages/asodya_ui/IBM Plex Sans Thai',
      );
      expect(
        AsodyaTypography.monoFontFamily,
        'packages/asodya_ui/Ubuntu Sans Mono',
      );
      expect(
        AsodyaTypography.uiFontFallback,
        contains('packages/asodya_ui/IBM Plex Sans Thai'),
      );

      final TextTheme theme = AsodyaTypography.textTheme(
        primaryInk: AsodyaColors.darkInkPrimary,
        mutedInk: AsodyaColors.darkInkMuted,
      );
      expect(theme.bodyMedium?.fontFamily, 'packages/asodya_ui/Ubuntu Sans');
      expect(
        theme.bodyMedium?.fontFamilyFallback,
        contains('packages/asodya_ui/IBM Plex Sans Thai'),
      );

      final TextStyle mono = AsodyaTypography.monoStyle();
      expect(mono.fontFamily, 'packages/asodya_ui/Ubuntu Sans Mono');
      expect(mono.fontFeatures, contains(const FontFeature.tabularFigures()));

      final TextStyle thai = AsodyaTypography.thaiStyle();
      expect(thai.fontFamily, 'packages/asodya_ui/IBM Plex Sans Thai');
    });

    test('spacing exposes responsive breakpoints and 560px proportion guards',
        () {
      expect(AsodyaSpacing.formMaxWidth, 560.0);
      expect(AsodyaSpacing.cardDefaultMaxWidth, 560.0);

      expect(AsodyaSpacing.isMobile(599), isTrue);
      expect(AsodyaSpacing.isMobile(600), isFalse);
      expect(AsodyaSpacing.isTablet(600), isTrue);
      expect(AsodyaSpacing.isTablet(1023), isTrue);
      expect(AsodyaSpacing.isTablet(1024), isFalse);
      expect(AsodyaSpacing.isDesktop(1024), isTrue);
    });
  });

  group('AsodyaTheme, AsodyaThemeExtension, and AsodyaMotionTheme', () {
    test('dark and light themes register extensions and minimal3dMode flag',
        () {
      final ThemeData dark = AsodyaTheme.dark(minimal3dMode: true);
      final ThemeData light = AsodyaTheme.light(
        minimal3dMode: false,
        reducedMotion: true,
      );

      final AsodyaThemeExtension? darkExt =
          dark.extension<AsodyaThemeExtension>();
      final AsodyaMotionTheme? darkMotion = dark.extension<AsodyaMotionTheme>();
      expect(darkExt, isNotNull);
      expect(darkMotion, isNotNull);
      expect(darkExt!.minimal3dMode, isTrue);
      expect(darkMotion!.minimal3dMode, isTrue);
      expect(dark.scaffoldBackgroundColor, const Color(0xFF0B0C10));

      final AsodyaThemeExtension? lightExt =
          light.extension<AsodyaThemeExtension>();
      final AsodyaMotionTheme? lightMotion =
          light.extension<AsodyaMotionTheme>();
      expect(lightExt, isNotNull);
      expect(lightMotion, isNotNull);
      expect(lightExt!.minimal3dMode, isFalse);
      expect(lightMotion!.reducedMotion, isTrue);
      expect(lightMotion.effectiveFast, Duration.zero);
      expect(light.scaffoldBackgroundColor, const Color(0xFFF7F8FA));
    });

    test('theme extensions support copyWith and lerp', () {
      const AsodyaThemeExtension dark = AsodyaThemeExtension.dark();
      const AsodyaThemeExtension light =
          AsodyaThemeExtension.light(minimal3dMode: true);

      final AsodyaThemeExtension toggled = dark.copyWith(minimal3dMode: true);
      expect(toggled.minimal3dMode, isTrue);
      expect(toggled.motion.minimal3dMode, isTrue);

      final AsodyaThemeExtension mid = dark.lerp(light, 0.75);
      expect(mid.minimal3dMode, isTrue);
      expect(mid.brightness, Brightness.light);
    });

    testWidgets('AsodyaTheme.isMinimal3dMode reads from BuildContext', (
      WidgetTester tester,
    ) async {
      bool? resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: AsodyaTheme.dark(minimal3dMode: true),
          home: Builder(
            builder: (BuildContext context) {
              resolved = AsodyaTheme.isMinimal3dMode(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved, isTrue);
    });
  });
}
