import 'dart:math' as math;

import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_theme.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.1 relative luminance.
double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color foreground, Color background) {
  final double a = _luminance(foreground);
  final double b = _luminance(background);
  final double lighter = math.max(a, b);
  final double darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('palette', () {
    test('matches the semantic tokens', () {
      expect(AppColors.bgBase, const Color(0xFFFAF6EF));
      expect(AppColors.bgRaised, const Color(0xFFFFFFFF));
      expect(AppColors.bgSunken, const Color(0xFFF0EADF));
      expect(AppColors.textPrimary, const Color(0xFF2B2620));
      expect(AppColors.textSecondary, const Color(0xFF5C554C));
      expect(AppColors.textInverse, const Color(0xFFFAF6EF));
      expect(AppColors.primary500, const Color(0xFF456F7A));
      expect(AppColors.primary600, const Color(0xFF3E6A76));
      expect(AppColors.primary100, const Color(0xFFDCEAEC));
      expect(AppColors.accent500, const Color(0xFF8C5A1F));
      expect(AppColors.accent100, const Color(0xFFF5E7CE));
      expect(AppColors.supportSage, const Color(0xFF819B78));
      expect(AppColors.supportLavender, const Color(0xFFA79BB5));
      expect(AppColors.success500, const Color(0xFF4C704C));
      expect(AppColors.warning500, const Color(0xFF9E5941));
      expect(AppColors.danger500, const Color(0xFFA54E3D));
    });

    test('deep berry body text is at least 4.5:1 on every surface', () {
      const List<Color> surfaces = <Color>[
        AppColors.brightIvory,
        AppColors.white,
        AppColors.surfaceLow,
        AppColors.surfaceHigh,
        AppColors.surfaceHighest,
        AppColors.blushRose,
        AppColors.brightLavender,
        AppColors.sunshineChampagne,
      ];
      for (final Color surface in surfaces) {
        expect(
          _contrast(AppColors.deepBerry, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'deepBerry on $surface',
        );
      }
    });

    test('white text on royal plum is at least 4.5:1', () {
      expect(
        _contrast(AppColors.white, AppColors.royalPlum),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('error red is readable on ivory', () {
      expect(
        _contrast(AppColors.berryRed, AppColors.brightIvory),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('muted text is still readable on ivory', () {
      expect(
        _contrast(AppColors.onSurfaceMuted, AppColors.brightIvory),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  group('theme', () {
    testWidgets('uses the manual scheme and never a generated seed', (
      WidgetTester tester,
    ) async {
      final ThemeData theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppColors.royalPlum);
      expect(theme.colorScheme.surface, AppColors.brightIvory);
      expect(theme.colorScheme.onSurface, AppColors.deepBerry);
      expect(theme.scaffoldBackgroundColor, AppColors.brightIvory);
      expect(theme.textTheme.bodyMedium?.fontFamily, AppTypography.notoSans);
    });

    testWidgets('buttons meet the 56dp minimum target', (
      WidgetTester tester,
    ) async {
      final ThemeData theme = AppTheme.light();
      final Size? size = theme.filledButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );
      expect(size?.height, greaterThanOrEqualTo(56));
    });

    testWidgets('text theme grows and keeps the bundled family', (
      WidgetTester tester,
    ) async {
      final TextTheme text = AppTypography.textThemeFor(const Locale('en'));
      expect(text.bodyMedium?.fontFamily, AppTypography.notoSans);
      expect(text.bodyMedium?.fontSize, greaterThanOrEqualTo(18));
      expect(text.displayLarge?.fontSize, greaterThanOrEqualTo(30));
    });
  });
}
